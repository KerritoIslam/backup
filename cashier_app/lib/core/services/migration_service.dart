import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MigrationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _itemCollection = FirebaseFirestore.instance.collection('item');
  static const String _migrationKey = 'category_to_image_migration_completed';

  /// Check if migration has been completed
  Future<bool> isMigrationCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_migrationKey) ?? false;
    } catch (e) {
      print('Error checking migration completion status: $e');
      return false;
    }
  }

  /// Mark migration as completed
  Future<void> markMigrationCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_migrationKey, true);
    } catch (e) {
      print('Error marking migration as completed: $e');
    }
  }

  /// Run migration if needed
  Future<void> runMigrationIfNeeded() async {
    try {
      // Check if migration has already been completed
      if (await isMigrationCompleted()) {
        print('Migration already completed, skipping...');
        return;
      }

      // Check if migration is needed
      final status = await checkMigrationStatus();
      if (status['needsMigration'] == true) {
        print('Migration needed, starting...');
        await migrateItemsCategoryToImageUrl();
        await markMigrationCompleted();
        print('Migration completed and marked as done');
      } else {
        print('No migration needed, marking as completed');
        await markMigrationCompleted();
      }
    } catch (e) {
      print('Error during migration check: $e');
    }
  }

  /// Migrate existing items: set imageUrl to lable value and remove lable field
  Future<void> migrateItemsCategoryToImageUrl() async {
    try {
      print('Starting migration: moving category (lable) to imageUrl...');
      
      // Get all items
      final QuerySnapshot snapshot = await _itemCollection.get();
      int migratedCount = 0;
      int skippedCount = 0;
      
      for (QueryDocumentSnapshot doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final String docId = doc.id;
        
        // Check if item has a lable field
        if (data.containsKey('lable') && data['lable'] != null && data['lable'].toString().isNotEmpty) {
          final String? lableValue = data['lable'] as String?;
          
          // Only migrate if imageUrl is empty or null
          if (data['imageUrl'] == null || data['imageUrl'].toString().isEmpty) {
            // Update the document: set imageUrl to lable value and remove lable
            await _itemCollection.doc(docId).update({
              'imageUrl': lableValue,
              'lable': FieldValue.delete(), // Remove the lable field
            });
            migratedCount++;
            print('Migrated item $docId: lable "$lableValue" -> imageUrl');
          } else {
            // If imageUrl already exists, just remove the lable field
            await _itemCollection.doc(docId).update({
              'lable': FieldValue.delete(),
            });
            skippedCount++;
            print('Skipped item $docId: imageUrl already exists, removed lable only');
          }
        } else {
          // No lable field, just remove it if it exists
          if (data.containsKey('lable')) {
            await _itemCollection.doc(docId).update({
              'lable': FieldValue.delete(),
            });
            skippedCount++;
            print('Removed empty lable field from item $docId');
          }
        }
      }
      
      print('Migration completed!');
      print('Items migrated: $migratedCount');
      print('Items skipped: $skippedCount');
      print('Total items processed: ${snapshot.docs.length}');
      
    } catch (e) {
      print('Error during migration: $e');
      throw Exception('Migration failed: $e');
    }
  }

  /// Check migration status
  Future<Map<String, dynamic>> checkMigrationStatus() async {
    try {
      final QuerySnapshot snapshot = await _itemCollection.get();
      int totalItems = snapshot.docs.length;
      int itemsWithLable = 0;
      int itemsWithImageUrl = 0;
      int itemsWithBoth = 0;
      
      for (QueryDocumentSnapshot doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        
        bool hasLable = data.containsKey('lable') && data['lable'] != null && data['lable'].toString().isNotEmpty;
        bool hasImageUrl = data.containsKey('imageUrl') && data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty;
        
        if (hasLable) itemsWithLable++;
        if (hasImageUrl) itemsWithImageUrl++;
        if (hasLable && hasImageUrl) itemsWithBoth++;
      }
      
      return {
        'totalItems': totalItems,
        'itemsWithLable': itemsWithLable,
        'itemsWithImageUrl': itemsWithImageUrl,
        'itemsWithBoth': itemsWithBoth,
        'needsMigration': itemsWithLable > 0,
      };
    } catch (e) {
      print('Error checking migration status: $e');
      return {
        'error': e.toString(),
        'needsMigration': false,
      };
    }
  }

  /// Manual migration trigger (for testing)
  Future<void> runManualMigration() async {
    try {
      print('Running manual migration...');
      
      // Check migration status first
      final status = await checkMigrationStatus();
      print('Current status: $status');
      
      if (status['needsMigration'] == true) {
        await migrateItemsCategoryToImageUrl();
        await markMigrationCompleted();
        
        // Check final status
        final finalStatus = await checkMigrationStatus();
        print('Final status: $finalStatus');
      } else {
        print('No migration needed');
        await markMigrationCompleted();
      }
    } catch (e) {
      print('Manual migration failed: $e');
      rethrow;
    }
  }

  /// Test method to verify the service works
  Future<void> testMigrationService() async {
    try {
      print('Testing MigrationService...');
      
      // Test migration status check
      final needsMigrationCheck = await checkMigrationStatus();
      print('Needs migration: $needsMigrationCheck');
      
      // Test migration status details
      final status = await checkMigrationStatus();
      print('Migration status: $status');
      
      // If migration is needed, run it
      if (needsMigrationCheck['needsMigration'] == true) {
        await migrateItemsCategoryToImageUrl();
        
        // Check status again
        final newStatus = await checkMigrationStatus();
        print('New migration status: $newStatus');
      }
      
      print('MigrationService test completed successfully!');
    } catch (e) {
      print('MigrationService test failed: $e');
      rethrow;
    }
  }
} 