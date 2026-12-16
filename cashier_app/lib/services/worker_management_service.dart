import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cashier/core/models/app_user.dart';

class WorkerManagementService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _rolesCollection = _firestore.collection('roles');
  static final CollectionReference _invitationsCollection = _firestore.collection('invitations');
  static final CollectionReference _workerAdminRelationshipsCollection = _firestore.collection('workerAdminRelationships');

  // Default invitation expiry duration (7 days)
  static const Duration _defaultInvitationExpiry = Duration(days: 7);

  /// Get workers who have accepted invitations from a specific admin
  static Future<List<AppUser>> getMyWorkers(String adminId) async {
    try {
      print('DEBUG: Getting workers for admin: $adminId');
      
      // First, get all accepted invitations from this admin
      final acceptedInvitations = await _invitationsCollection
          .where('fromUserId', isEqualTo: adminId)
          .where('status', isEqualTo: 'accepted')
          .get();
      
      print('DEBUG: Found ${acceptedInvitations.docs.length} accepted invitations');
      
      // Also check for active worker-admin relationships (for backward compatibility)
      final activeRelationships = await _workerAdminRelationshipsCollection
          .where('adminId', isEqualTo: adminId)
          .where('status', isEqualTo: 'active')
          .get();
      
      print('DEBUG: Found ${activeRelationships.docs.length} active relationships');
      
      // Collect all worker IDs from both sources
      final Set<String> workerIds = {};
      
      // Add worker IDs from accepted invitations
      for (final doc in acceptedInvitations.docs) {
        final data = doc.data() as Map<String, dynamic>;
        workerIds.add(data['toUserId'] as String);
      }
      
      // Add worker IDs from active relationships
      for (final doc in activeRelationships.docs) {
        final data = doc.data() as Map<String, dynamic>;
        workerIds.add(data['workerId'] as String);
      }
      
      print('DEBUG: Total unique worker IDs: ${workerIds.length}');
      
      // Fetch worker details for all collected IDs
      List<AppUser> workers = [];
      for (final workerId in workerIds) {
        try {
          final workerDoc = await _rolesCollection.doc(workerId).get();
          if (workerDoc.exists) {
            final data = workerDoc.data() as Map<String, dynamic>;
            // Only include if they still have worker role
            if (data['role'] == 'worker') {
              workers.add(AppUser.fromFirestore(data, workerId));
            }
          }
        } catch (e) {
          print('Error fetching worker $workerId: $e');
        }
      }
      
      print('DEBUG: Returning ${workers.length} valid workers');
      return workers;
    } catch (e) {
      print('Error getting my workers: $e');
      return [];
    }
  }

  /// Get all users who can be invited (workers not already invited or working for this admin)
  static Future<List<AppUser>> getInvitableUsers(String adminId, String searchQuery) async {
    try {
      print('DEBUG: Getting invitable users for admin: $adminId, query: $searchQuery');
      
      // Get all workers
      Query workersQuery = _rolesCollection.where('role', isEqualTo: 'worker');
      
      // Apply search filter if provided
      if (searchQuery.isNotEmpty) {
        workersQuery = workersQuery
            .where('Title', isGreaterThanOrEqualTo: searchQuery)
            .where('Title', isLessThanOrEqualTo: searchQuery + '\uf8ff');
      }
      
      final workersSnapshot = await workersQuery.get();
      print('DEBUG: Found ${workersSnapshot.docs.length} workers matching search');
      
      // Get all invitations from this admin (pending, accepted, or rejected)
      final myInvitations = await _invitationsCollection
          .where('fromUserId', isEqualTo: adminId)
          .get();
      
      // Get all active relationships for this admin
      final myRelationships = await _workerAdminRelationshipsCollection
          .where('adminId', isEqualTo: adminId)
          .where('status', isEqualTo: 'active')
          .get();
      
      // Create sets of user IDs that are already invited or have active relationships
      final Set<String> alreadyInvitedIds = myInvitations.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['toUserId'] as String)
          .toSet();
      
      final Set<String> activeWorkerIds = myRelationships.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['workerId'] as String)
          .toSet();
      
      print('DEBUG: Already invited: ${alreadyInvitedIds.length}, Active workers: ${activeWorkerIds.length}');
      
      // Filter out workers who are already invited or have active relationships
      List<AppUser> invitableUsers = [];
      for (final doc in workersSnapshot.docs) {
        final workerId = doc.id;
        
        // Skip if this worker is already invited or has an active relationship
        if (alreadyInvitedIds.contains(workerId) || activeWorkerIds.contains(workerId)) {
          continue;
        }
        
        // Skip if it's the admin themselves
        if (workerId == adminId) {
          continue;
        }
        
        final data = doc.data() as Map<String, dynamic>;
        invitableUsers.add(AppUser.fromFirestore(data, workerId));
      }
      
      print('DEBUG: Returning ${invitableUsers.length} invitable users');
      return invitableUsers;
    } catch (e) {
      print('Error getting invitable users: $e');
      return [];
    }
  }

  /// Send an invitation from admin to worker
  static Future<bool> sendInvitation(String adminId, String workerId, {Duration? expiryDuration}) async {
    try {
      print('DEBUG: Sending invitation from $adminId to $workerId');
      
      // Check for existing pending invitation
      final existing = await _invitationsCollection
          .where('fromUserId', isEqualTo: adminId)
          .where('toUserId', isEqualTo: workerId)
          .where('status', isEqualTo: 'pending')
          .get();
      
      if (existing.docs.isNotEmpty) {
        print('DEBUG: Pending invitation already exists');
        return false;
      }
      
      // Calculate expiry time
      final expiresAt = Timestamp.fromDate(
        DateTime.now().add(expiryDuration ?? _defaultInvitationExpiry)
      );
      
      // Create new invitation
      await _invitationsCollection.add({
        'fromUserId': adminId,
        'toUserId': workerId,
        'status': 'pending',
        'timestamp': FieldValue.serverTimestamp(),
        'expiresAt': expiresAt,
      });
      
      print('DEBUG: Invitation sent successfully, expires at $expiresAt');
      return true;
    } catch (e) {
      print('Error sending invitation: $e');
      return false;
    }
  }

  /// Accept an invitation (called by worker)
  static Future<bool> acceptInvitation(String invitationId, String workerId) async {
    try {
      print('DEBUG: Accepting invitation $invitationId by worker $workerId');
      
      // Get the invitation data
      final invitationDoc = await _invitationsCollection.doc(invitationId).get();
      if (!invitationDoc.exists) {
        print('DEBUG: Invitation not found');
        return false;
      }
      
      final data = invitationDoc.data() as Map<String, dynamic>;
      final adminId = data['fromUserId'] as String?;
      final toUserId = data['toUserId'] as String?;
      final status = data['status'] as String?;
      final expiresAt = data['expiresAt'] as Timestamp?;
      
      // Verify this invitation is for the current worker
      if (toUserId != workerId) {
        print('DEBUG: Invitation is not for this worker');
        return false;
      }
      
      // Check if invitation is still pending
      if (status != 'pending') {
        print('DEBUG: Invitation is not pending (status: $status)');
        return false;
      }
      
      // Check if invitation has expired
      if (expiresAt != null && expiresAt.toDate().isBefore(DateTime.now())) {
        print('DEBUG: Invitation has expired');
        // Update status to expired
        await _invitationsCollection.doc(invitationId).update({
          'status': 'expired',
          'expiredAt': FieldValue.serverTimestamp(),
        });
        return false;
      }
      
      // Update invitation status to accepted
      await _invitationsCollection.doc(invitationId).update({
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });
      
      // Create worker-admin relationship
      if (adminId != null) {
        await _workerAdminRelationshipsCollection.add({
          'adminId': adminId,
          'workerId': workerId,
          'status': 'active',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      
      print('DEBUG: Invitation accepted successfully');
      return true;
    } catch (e) {
      print('Error accepting invitation: $e');
      return false;
    }
  }

  /// Reject an invitation (called by worker)
  static Future<bool> rejectInvitation(String invitationId, String workerId) async {
    try {
      print('DEBUG: Rejecting invitation $invitationId by worker $workerId');
      
      // Get the invitation data
      final invitationDoc = await _invitationsCollection.doc(invitationId).get();
      if (!invitationDoc.exists) {
        print('DEBUG: Invitation not found');
        return false;
      }
      
      final data = invitationDoc.data() as Map<String, dynamic>;
      final toUserId = data['toUserId'] as String?;
      final status = data['status'] as String?;
      
      // Verify this invitation is for the current worker
      if (toUserId != workerId) {
        print('DEBUG: Invitation is not for this worker');
        return false;
      }
      
      // Check if invitation is still pending
      if (status != 'pending') {
        print('DEBUG: Invitation is not pending (status: $status)');
        return false;
      }
      
      // Update invitation status to rejected
      await _invitationsCollection.doc(invitationId).update({
        'status': 'rejected',
        'rejectedAt': FieldValue.serverTimestamp(),
      });
      
      print('DEBUG: Invitation rejected successfully');
      return true;
    } catch (e) {
      print('Error rejecting invitation: $e');
      return false;
    }
  }

  /// Cancel an invitation (called by admin)
  static Future<bool> cancelInvitation(String invitationId, String adminId) async {
    try {
      print('DEBUG: Canceling invitation $invitationId by admin $adminId');
      
      // Get the invitation data
      final invitationDoc = await _invitationsCollection.doc(invitationId).get();
      if (!invitationDoc.exists) {
        print('DEBUG: Invitation not found');
        return false;
      }
      
      final data = invitationDoc.data() as Map<String, dynamic>;
      final fromUserId = data['fromUserId'] as String?;
      final status = data['status'] as String?;
      
      // Verify this invitation is from the current admin
      if (fromUserId != adminId) {
        print('DEBUG: Invitation is not from this admin');
        return false;
      }
      
      // Check if invitation is still pending
      if (status != 'pending') {
        print('DEBUG: Invitation is not pending (status: $status)');
        return false;
      }
      
      // Update invitation status to canceled
      await _invitationsCollection.doc(invitationId).update({
        'status': 'canceled',
        'canceledAt': FieldValue.serverTimestamp(),
      });
      
      print('DEBUG: Invitation canceled successfully');
      return true;
    } catch (e) {
      print('Error canceling invitation: $e');
      return false;
    }
  }

  /// Get sent invitations for an admin
  static Future<List<Map<String, dynamic>>> getSentInvitations(String adminId) async {
    try {
      final snap = await _invitationsCollection
          .where('fromUserId', isEqualTo: adminId)
          .orderBy('timestamp', descending: true)
          .get();
      
      List<Map<String, dynamic>> invitations = [];
      for (final doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        
        // Fetch worker name
        String workerName = '';
        try {
          final workerDoc = await _rolesCollection.doc(data['toUserId'] as String).get();
          final workerData = workerDoc.data() as Map<String, dynamic>?;
          workerName = (workerData?['Title'] as String?) ?? '';
        } catch (e) {
          print('Error fetching worker name: $e');
        }
        
        // Check if invitation has expired
        final expiresAt = data['expiresAt'] as Timestamp?;
        final status = data['status'] as String?;
        bool isExpired = false;
        
        if (status == 'pending' && expiresAt != null && expiresAt.toDate().isBefore(DateTime.now())) {
          isExpired = true;
          // Optionally update the status to expired here
          // await doc.reference.update({'status': 'expired'});
        }
        
        invitations.add({
          ...data,
          'id': doc.id,
          'workerName': workerName,
          'isExpired': isExpired,
        });
      }
      
      return invitations;
    } catch (e) {
      print('Error getting sent invitations: $e');
      return [];
    }
  }

  /// Get received invitations for a worker
  static Future<List<Map<String, dynamic>>> getReceivedInvitations(String workerId) async {
    try {
      final snap = await _invitationsCollection
          .where('toUserId', isEqualTo: workerId)
          .orderBy('timestamp', descending: true)
          .get();
      
      List<Map<String, dynamic>> invitations = [];
      for (final doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        
        // Fetch admin name
        String adminName = '';
        try {
          final adminDoc = await _rolesCollection.doc(data['fromUserId'] as String).get();
          final adminData = adminDoc.data() as Map<String, dynamic>?;
          adminName = (adminData?['Title'] as String?) ?? '';
        } catch (e) {
          print('Error fetching admin name: $e');
        }
        
        // Check if invitation has expired
        final expiresAt = data['expiresAt'] as Timestamp?;
        final status = data['status'] as String?;
        bool isExpired = false;
        
        if (status == 'pending' && expiresAt != null && expiresAt.toDate().isBefore(DateTime.now())) {
          isExpired = true;
        }
        
        invitations.add({
          ...data,
          'id': doc.id,
          'adminName': adminName,
          'isExpired': isExpired,
        });
      }
      
      return invitations;
    } catch (e) {
      print('Error getting received invitations: $e');
      return [];
    }
  }

  /// Remove a worker from admin's team (terminate relationship)
  static Future<bool> removeWorker(String adminId, String workerId) async {
    try {
      print('DEBUG: Removing worker $workerId from admin $adminId');
      
      // Update all active relationships to inactive
      final relationships = await _workerAdminRelationshipsCollection
          .where('adminId', isEqualTo: adminId)
          .where('workerId', isEqualTo: workerId)
          .where('status', isEqualTo: 'active')
          .get();
      
      for (final doc in relationships.docs) {
        await doc.reference.update({
          'status': 'inactive',
          'terminatedAt': FieldValue.serverTimestamp(),
        });
      }
      
      print('DEBUG: Worker removed successfully');
      return true;
    } catch (e) {
      print('Error removing worker: $e');
      return false;
    }
  }

  /// Clean up expired invitations (can be called periodically)
  static Future<int> cleanupExpiredInvitations() async {
    try {
      print('DEBUG: Cleaning up expired invitations');
      
      final expiredInvitations = await _invitationsCollection
          .where('status', isEqualTo: 'pending')
          .where('expiresAt', isLessThan: Timestamp.now())
          .get();
      
      int updatedCount = 0;
      for (final doc in expiredInvitations.docs) {
        await doc.reference.update({
          'status': 'expired',
          'expiredAt': FieldValue.serverTimestamp(),
        });
        updatedCount++;
      }
      
      print('DEBUG: Cleaned up $updatedCount expired invitations');
      return updatedCount;
    } catch (e) {
      print('Error cleaning up expired invitations: $e');
      return 0;
    }
  }
} 