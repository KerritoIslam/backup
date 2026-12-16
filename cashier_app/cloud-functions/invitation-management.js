const functions = require('firebase-functions');
const admin = require('firebase-admin');

// Initialize Firebase Admin
admin.initializeApp();

const db = admin.firestore();

/**
 * Automatically create worker-admin relationship when invitation is accepted
 */
exports.onInvitationAccepted = functions.firestore
  .document('invitations/{invitationId}')
  .onUpdate(async (change, context) => {
    const beforeData = change.before.data();
    const afterData = change.after.data();
    
    // Check if status changed from pending to accepted
    if (beforeData.status !== 'accepted' && afterData.status === 'accepted') {
      const adminId = afterData.fromUserId;
      const workerId = afterData.toUserId;
      
      try {
        // Create worker-admin relationship
        await db.collection('workerAdminRelationships').add({
          adminId: adminId,
          workerId: workerId,
          status: 'active',
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
          invitationId: context.params.invitationId,
        });
        
        console.log(`Created relationship: ${adminId} -> ${workerId}`);
        
        // Initialize worker earnings tracking
        await db.collection('workerEarnings').doc(workerId).set({
          currentEarnings: 0.0,
          lastResetDate: null,
          lastResetAmount: 0.0,
          lastUpdated: admin.firestore.FieldValue.serverTimestamp(),
        }, { merge: true });
        
        console.log(`Initialized earnings for worker: ${workerId}`);
        
      } catch (error) {
        console.error('Error creating relationship:', error);
        throw error;
      }
    }
  });

/**
 * Clean up relationships when invitation is rejected or canceled
 */
exports.onInvitationRejectedOrCanceled = functions.firestore
  .document('invitations/{invitationId}')
  .onUpdate(async (change, context) => {
    const beforeData = change.before.data();
    const afterData = change.after.data();
    
    // Check if status changed to rejected or canceled
    if (beforeData.status === 'pending' && 
        (afterData.status === 'rejected' || afterData.status === 'canceled')) {
      
      const adminId = afterData.fromUserId;
      const workerId = afterData.toUserId;
      
      try {
        // Find and deactivate any existing relationships
        const relationships = await db.collection('workerAdminRelationships')
          .where('adminId', '==', adminId)
          .where('workerId', '==', workerId)
          .where('status', '==', 'active')
          .get();
        
        const batch = db.batch();
        relationships.docs.forEach(doc => {
          batch.update(doc.ref, {
            status: 'inactive',
            terminatedAt: admin.firestore.FieldValue.serverTimestamp(),
            terminationReason: afterData.status,
          });
        });
        
        await batch.commit();
        console.log(`Deactivated ${relationships.docs.length} relationships for invitation: ${context.params.invitationId}`);
        
      } catch (error) {
        console.error('Error cleaning up relationships:', error);
        throw error;
      }
    }
  });

/**
 * Automatically expire invitations that have passed their expiry date
 * This function can be triggered by a scheduled Cloud Function
 */
exports.expireInvitations = functions.pubsub
  .schedule('every 1 hours')
  .onRun(async (context) => {
    try {
      const now = admin.firestore.Timestamp.now();
      
      // Find all pending invitations that have expired
      const expiredInvitations = await db.collection('invitations')
        .where('status', '==', 'pending')
        .where('expiresAt', '<', now)
        .get();
      
      if (expiredInvitations.empty) {
        console.log('No expired invitations found');
        return null;
      }
      
      const batch = db.batch();
      expiredInvitations.docs.forEach(doc => {
        batch.update(doc.ref, {
          status: 'expired',
          expiredAt: now,
        });
      });
      
      await batch.commit();
      console.log(`Expired ${expiredInvitations.docs.length} invitations`);
      
      return null;
    } catch (error) {
      console.error('Error expiring invitations:', error);
      throw error;
    }
  });

/**
 * Clean up old expired invitations (older than 30 days)
 * This function can be triggered by a scheduled Cloud Function
 */
exports.cleanupOldInvitations = functions.pubsub
  .schedule('every 24 hours')
  .onRun(async (context) => {
    try {
      const thirtyDaysAgo = admin.firestore.Timestamp.fromDate(
        new Date(Date.now() - 30 * 24 * 60 * 60 * 1000)
      );
      
      // Find old expired invitations
      const oldExpiredInvitations = await db.collection('invitations')
        .where('status', '==', 'expired')
        .where('expiredAt', '<', thirtyDaysAgo)
        .get();
      
      if (oldExpiredInvitations.empty) {
        console.log('No old expired invitations to clean up');
        return null;
      }
      
      const batch = db.batch();
      oldExpiredInvitations.docs.forEach(doc => {
        batch.delete(doc.ref);
      });
      
      await batch.commit();
      console.log(`Cleaned up ${oldExpiredInvitations.docs.length} old expired invitations`);
      
      return null;
    } catch (error) {
      console.error('Error cleaning up old invitations:', error);
      throw error;
    }
  });

/**
 * Send notification when invitation is sent (requires FCM setup)
 */
exports.sendInvitationNotification = functions.firestore
  .document('invitations/{invitationId}')
  .onCreate(async (snap, context) => {
    const invitationData = snap.data();
    
    // Only send notification for pending invitations
    if (invitationData.status !== 'pending') {
      return null;
    }
    
    try {
      // Get worker's FCM token (you'll need to store this in your user document)
      const workerDoc = await db.collection('roles').doc(invitationData.toUserId).get();
      const fcmToken = workerDoc.data()?.fcmToken;
      
      if (!fcmToken) {
        console.log('No FCM token found for worker:', invitationData.toUserId);
        return null;
      }
      
      // Get admin name
      const adminDoc = await db.collection('roles').doc(invitationData.fromUserId).get();
      const adminName = adminDoc.data()?.Title || 'مدير';
      
      // Send notification
      const message = {
        token: fcmToken,
        notification: {
          title: 'دعوة عمل جديدة',
          body: `لقد تلقيت دعوة عمل من ${adminName}`,
        },
        data: {
          invitationId: context.params.invitationId,
          adminId: invitationData.fromUserId,
          type: 'invitation',
        },
      };
      
      const response = await admin.messaging().send(message);
      console.log('Notification sent:', response);
      
      return null;
    } catch (error) {
      console.error('Error sending notification:', error);
      return null; // Don't throw error to avoid breaking the invitation creation
    }
  });

/**
 * Validate invitation before creation
 */
exports.validateInvitation = functions.firestore
  .document('invitations/{invitationId}')
  .onCreate(async (snap, context) => {
    const invitationData = snap.data();
    
    try {
      // Check if admin exists and has admin role
      const adminDoc = await db.collection('roles').doc(invitationData.fromUserId).get();
      if (!adminDoc.exists || adminDoc.data()?.role !== 'admin') {
        throw new functions.https.HttpsError(
          'permission-denied',
          'Only admins can send invitations'
        );
      }
      
      // Check if worker exists and has worker role
      const workerDoc = await db.collection('roles').doc(invitationData.toUserId).get();
      if (!workerDoc.exists || workerDoc.data()?.role !== 'worker') {
        throw new functions.https.HttpsError(
          'invalid-argument',
          'Can only invite users with worker role'
        );
      }
      
      // Check if invitation already exists
      const existingInvitation = await db.collection('invitations')
        .where('fromUserId', '==', invitationData.fromUserId)
        .where('toUserId', '==', invitationData.toUserId)
        .where('status', '==', 'pending')
        .get();
      
      if (!existingInvitation.empty) {
        throw new functions.https.HttpsError(
          'already-exists',
          'Pending invitation already exists'
        );
      }
      
      console.log('Invitation validation passed');
      return null;
    } catch (error) {
      console.error('Invitation validation failed:', error);
      // Delete the invalid invitation
      await snap.ref.delete();
      throw error;
    }
  }); 