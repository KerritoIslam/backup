import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/services/worker_management_service.dart';

class WorkerEarningsService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _rolesCollection = _firestore.collection('roles');
  static final CollectionReference _workerEarningsCollection = _firestore.collection('workerEarnings');

  /// Get all workers with their earnings data
  static Future<List<Map<String, dynamic>>> getAllWorkersWithEarnings({String? excludeUserId, String? adminUserId}) async {
    try {
      print('DEBUG: getAllWorkersWithEarnings called with excludeUserId: $excludeUserId, adminUserId: $adminUserId');
      
      List<Map<String, dynamic>> workersWithEarnings = [];
      
      if (adminUserId != null) {
        // Use the new service to get only workers who have accepted invitations from this admin
        final myWorkers = await WorkerManagementService.getMyWorkers(adminUserId);
        
        print('DEBUG: Found ${myWorkers.length} workers for admin $adminUserId');
        
        for (final worker in myWorkers) {
          // Skip the current user if excludeUserId is provided
          if (excludeUserId != null && worker.uid == excludeUserId) {
            print('DEBUG: Skipping worker ${worker.uid} (excluded user)');
            continue;
          }
          
          // Get earnings data for this worker
          final earningsDoc = await _workerEarningsCollection.doc(worker.uid).get();
          Map<String, dynamic> earningsData = {};
          
          if (earningsDoc.exists) {
            earningsData = earningsDoc.data() as Map<String, dynamic>;
          }

          final workerInfo = {
            'uid': worker.uid,
            'name': worker.name ?? 'غير معروف',
            'role': worker.role ?? 'worker',
            'date': worker.date,
            'totalIncome': worker.totalIncome ?? 0.0,
            'currentEarnings': earningsData['currentEarnings'] ?? 0.0,
            'lastResetDate': earningsData['lastResetDate'],
            'lastResetAmount': earningsData['lastResetAmount'] ?? 0.0,
          };
          
          print('DEBUG: Adding worker: ${workerInfo['name']} (${workerInfo['uid']})');
          workersWithEarnings.add(workerInfo);
        }
      } else {
        // Fallback to old logic if no adminUserId provided (for backward compatibility)
        print('DEBUG: No adminUserId provided, using fallback logic');
        
        // Get all workers from roles collection
        final workersSnapshot = await _rolesCollection
            .where('role', isEqualTo: 'worker')
            .get();

        print('DEBUG: Found ${workersSnapshot.docs.length} total workers in roles collection');

        for (final workerDoc in workersSnapshot.docs) {
          print('DEBUG: Processing worker: ${workerDoc.id}');
          
          // Skip the current user if excludeUserId is provided
          if (excludeUserId != null && workerDoc.id == excludeUserId) {
            print('DEBUG: Skipping worker ${workerDoc.id} (excluded user)');
            continue;
          }
          
          // Also skip users who have admin role (additional safety check)
          final workerData = workerDoc.data() as Map<String, dynamic>;
          if (workerData['role'] == 'admin') {
            print('DEBUG: Skipping worker ${workerDoc.id} (has admin role)');
            continue;
          }
          
          // Get earnings data for this worker
          final earningsDoc = await _workerEarningsCollection.doc(workerDoc.id).get();
          Map<String, dynamic> earningsData = {};
          
          if (earningsDoc.exists) {
            earningsData = earningsDoc.data() as Map<String, dynamic>;
          }

          final workerInfo = {
            'uid': workerDoc.id,
            'name': workerData['Title'] ?? 'غير معروف',
            'role': workerData['role'] ?? 'worker',
            'date': workerData['date'],
            'totalIncome': workerData['totalIncome'] ?? 0.0,
            'currentEarnings': earningsData['currentEarnings'] ?? 0.0,
            'lastResetDate': earningsData['lastResetDate'],
            'lastResetAmount': earningsData['lastResetAmount'] ?? 0.0,
          };
          
          print('DEBUG: Adding worker: ${workerInfo['name']} (${workerInfo['uid']})');
          workersWithEarnings.add(workerInfo);
        }
      }

      print('DEBUG: Returning ${workersWithEarnings.length} workers with earnings');
      return workersWithEarnings;
    } catch (e) {
      print('Error fetching workers with earnings: $e');
      return [];
    }
  }

  /// Add earnings to a worker's account
  static Future<void> addEarnings(String workerId, double amount) async {
    try {
      // Update the worker's earnings document
      await _workerEarningsCollection.doc(workerId).set({
        'currentEarnings': FieldValue.increment(amount),
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Also update the totalIncome in the roles collection for backward compatibility
      await _rolesCollection.doc(workerId).update({
        'totalIncome': FieldValue.increment(amount),
      });

      print('Added $amount to worker $workerId earnings');
    } catch (e) {
      print('Error adding earnings to worker: $e');
      throw e;
    }
  }

  /// Reset a worker's earnings to 0
  static Future<void> resetWorkerEarnings(String workerId) async {
    try {
      // Get current earnings before resetting
      final earningsDoc = await _workerEarningsCollection.doc(workerId).get();
      double currentEarnings = 0.0;
      
      if (earningsDoc.exists) {
        final data = earningsDoc.data() as Map<String, dynamic>;
        currentEarnings = (data['currentEarnings'] as num?)?.toDouble() ?? 0.0;
      }

      // Reset earnings to 0 and record the reset
      await _workerEarningsCollection.doc(workerId).set({
        'currentEarnings': 0.0,
        'lastResetDate': FieldValue.serverTimestamp(),
        'lastResetAmount': currentEarnings,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Also reset totalIncome in roles collection for backward compatibility
      await _rolesCollection.doc(workerId).update({
        'totalIncome': 0.0,
      });

      print('Reset earnings for worker $workerId. Previous amount: $currentEarnings');
    } catch (e) {
      print('Error resetting worker earnings: $e');
      throw e;
    }
  }

  /// Get earnings data for a specific worker
  static Future<Map<String, dynamic>?> getWorkerEarnings(String workerId) async {
    try {
      final doc = await _workerEarningsCollection.doc(workerId).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error fetching worker earnings: $e');
      return null;
    }
  }

  /// Initialize earnings tracking for a new worker
  static Future<void> initializeWorkerEarnings(String workerId) async {
    try {
      await _workerEarningsCollection.doc(workerId).set({
        'currentEarnings': 0.0,
        'lastResetDate': null,
        'lastResetAmount': 0.0,
        'lastUpdated': FieldValue.serverTimestamp(),
      });
      print('Initialized earnings tracking for worker $workerId');
    } catch (e) {
      print('Error initializing worker earnings: $e');
      throw e;
    }
  }

  /// Create a worker-admin relationship when a worker accepts an invitation
  static Future<void> createWorkerAdminRelationship(String adminId, String workerId) async {
    try {
      await _firestore.collection('workerAdminRelationships').add({
        'adminId': adminId,
        'workerId': workerId,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('Created worker-admin relationship: $adminId -> $workerId');
    } catch (e) {
      print('Error creating worker-admin relationship: $e');
      throw e;
    }
  }
} 