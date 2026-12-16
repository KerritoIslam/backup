import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/services/worker_management_service.dart';

class WorkerMigrationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _rolesCollection = _firestore.collection('roles');
  static const String _migrationKey = 'worker_invitation_migration_completed';

  /// Check if migration has been completed
  static Future<bool> isMigrationCompleted() async {
    try {
      final migrationDoc = await _firestore.collection('system').doc('migrations').get();
      final data = migrationDoc.data() as Map<String, dynamic>?;
      return data?[_migrationKey] == true;
    } catch (e) {
      print('Error checking migration completion status: $e');
      return false;
    }
  }

  /// Mark migration as completed
  static Future<void> markMigrationCompleted() async {
    try {
      await _firestore.collection('system').doc('migrations').set({
        _migrationKey: true,
        'completedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error marking migration as completed: $e');
    }
  }

  /// Run migration to create invitations for existing worker-admin relationships
  static Future<void> runMigrationIfNeeded() async {
    try {
      // Check if migration has already been completed
      if (await isMigrationCompleted()) {
        print('Worker invitation migration already completed, skipping...');
        return;
      }

      print('Starting worker invitation migration...');

      // Get all users with admin role
      final adminsSnapshot = await _rolesCollection
          .where('role', isEqualTo: 'admin')
          .get();

      print('Found ${adminsSnapshot.docs.length} admins');

      // Get all users with worker role
      final workersSnapshot = await _rolesCollection
          .where('role', isEqualTo: 'worker')
          .get();

      print('Found ${workersSnapshot.docs.length} workers');

      // For each admin, create accepted invitations for all workers
      // This simulates the old behavior where all workers were visible to all admins
      int invitationsCreated = 0;
      
      for (final adminDoc in adminsSnapshot.docs) {
        final adminId = adminDoc.id;
        final adminData = adminDoc.data() as Map<String, dynamic>;
        
        print('Processing admin: ${adminData['Title']} ($adminId)');
        
        for (final workerDoc in workersSnapshot.docs) {
          final workerId = workerDoc.id;
          final workerData = workerDoc.data() as Map<String, dynamic>;
          
          // Skip if admin is trying to invite themselves
          if (adminId == workerId) {
            continue;
          }
          
          // Check if invitation already exists
          final existingInvitation = await _firestore.collection('invitations')
              .where('fromUserId', isEqualTo: adminId)
              .where('toUserId', isEqualTo: workerId)
              .get();
          
          if (existingInvitation.docs.isEmpty) {
            // Create accepted invitation (simulating that all workers accepted)
            await _firestore.collection('invitations').add({
              'fromUserId': adminId,
              'toUserId': workerId,
              'status': 'accepted',
              'timestamp': FieldValue.serverTimestamp(),
              'acceptedAt': FieldValue.serverTimestamp(),
              'migrated': true, // Mark as migrated for tracking
            });
            
            // Create worker-admin relationship
            await _firestore.collection('workerAdminRelationships').add({
              'adminId': adminId,
              'workerId': workerId,
              'status': 'active',
              'createdAt': FieldValue.serverTimestamp(),
              'migrated': true, // Mark as migrated for tracking
            });
            
            invitationsCreated++;
            print('Created invitation: $adminId -> $workerId');
          }
        }
      }

      print('Migration completed. Created $invitationsCreated invitations.');
      
      // Mark migration as completed
      await markMigrationCompleted();
      
    } catch (e) {
      print('Error during worker invitation migration: $e');
      rethrow;
    }
  }

  /// Clean up migrated data (optional - for testing)
  static Future<void> cleanupMigratedData() async {
    try {
      print('Cleaning up migrated data...');
      
      // Delete all invitations marked as migrated
      final migratedInvitations = await _firestore.collection('invitations')
          .where('migrated', isEqualTo: true)
          .get();
      
      for (final doc in migratedInvitations.docs) {
        await doc.reference.delete();
      }
      
      // Delete all relationships marked as migrated
      final migratedRelationships = await _firestore.collection('workerAdminRelationships')
          .where('migrated', isEqualTo: true)
          .get();
      
      for (final doc in migratedRelationships.docs) {
        await doc.reference.delete();
      }
      
      // Reset migration flag
      await _firestore.collection('system').doc('migrations').update({
        _migrationKey: false,
      });
      
      print('Cleanup completed. Deleted ${migratedInvitations.docs.length} invitations and ${migratedRelationships.docs.length} relationships.');
      
    } catch (e) {
      print('Error during cleanup: $e');
      rethrow;
    }
  }

  /// Get migration status
  static Future<Map<String, dynamic>> getMigrationStatus() async {
    try {
      final migrationDoc = await _firestore.collection('system').doc('migrations').get();
      final data = migrationDoc.data() as Map<String, dynamic>?;
      
      final isCompleted = data?[_migrationKey] == true;
      final completedAt = data?['completedAt'];
      
      // Count invitations and relationships
      final invitationsCount = await _firestore.collection('invitations').count().get();
      final relationshipsCount = await _firestore.collection('workerAdminRelationships').count().get();
      
      return {
        'isCompleted': isCompleted,
        'completedAt': completedAt,
        'invitationsCount': invitationsCount.count,
        'relationshipsCount': relationshipsCount.count,
      };
    } catch (e) {
      print('Error getting migration status: $e');
      return {
        'isCompleted': false,
        'completedAt': null,
        'invitationsCount': 0,
        'relationshipsCount': 0,
        'error': e.toString(),
      };
    }
  }
} 