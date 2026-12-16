import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_type.dart';

class ItemTypesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'item_types';

  // Get all item types sorted by name (simpler query to avoid index issues)
  Stream<List<ItemType>> getItemTypes() {
    return _firestore
        .collection(_collection)
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      final types = snapshot.docs
          .map((doc) => ItemType.fromFirestore(doc.data(), doc.id))
          .toList();
      
      // Sort by item count in memory (descending) to avoid complex Firestore queries
      types.sort((a, b) => b.itemCount.compareTo(a.itemCount));
      
      return types;
    });
  }

  // Create a new item type
  Future<String?> createItemType(String name, String iconName, {List<String>? itemIds}) async {
    final now = DateTime.now();
    final itemType = ItemType(
      id: '', // Will be set by Firestore
      name: name.trim(),
      iconName: iconName,
      createdAt: now,
      updatedAt: now,
    );

    final docRef = await _firestore.collection(_collection).add(itemType.toFirestore());
    final typeId = docRef.id;

    // Associate items with the new type if provided
    if (itemIds != null && itemIds.isNotEmpty) {
      await _associateItemsWithType(typeId, itemIds);
    }

    return typeId;
  }

  // Update an item type
  Future<void> updateItemType(String id, String name, String iconName, {List<String>? itemIds}) async {
    final now = DateTime.now();
    final updates = {
      'name': name.trim(),
      'iconName': iconName,
      'updatedAt': Timestamp.fromDate(now),
    };

    await _firestore.collection(_collection).doc(id).update(updates);

    // Update item associations if provided
    if (itemIds != null) {
      await _updateItemAssociations(id, itemIds);
    }
  }

  // Associate items with a type
  Future<void> _associateItemsWithType(String typeId, List<String> itemIds) async {
    final batch = _firestore.batch();
    
    for (final itemId in itemIds) {
      final itemRef = _firestore.collection('item').doc(itemId);
      batch.update(itemRef, {
        'typeIds': FieldValue.arrayUnion([typeId])
      });
    }

    // Update the type's item count
    final typeRef = _firestore.collection(_collection).doc(typeId);
    batch.update(typeRef, {
      'itemCount': FieldValue.increment(itemIds.length)
    });

    await batch.commit();
  }

  // Update item associations for a type
  Future<void> _updateItemAssociations(String typeId, List<String> newItemIds) async {
    // First, get all current items that have this type
    final currentItemsQuery = await _firestore
        .collection('item')
        .where('typeIds', arrayContains: typeId)
        .get();
    
    final currentItemIds = currentItemsQuery.docs.map((doc) => doc.id).toSet();
    final newItemIdsSet = newItemIds.toSet();

    // Items to add this type to
    final itemsToAdd = newItemIdsSet.difference(currentItemIds);
    
    // Items to remove this type from
    final itemsToRemove = currentItemIds.difference(newItemIdsSet);

    final batch = _firestore.batch();

    // Add type to new items
    for (final itemId in itemsToAdd) {
      final itemRef = _firestore.collection('item').doc(itemId);
      batch.update(itemRef, {
        'typeIds': FieldValue.arrayUnion([typeId])
      });
    }

    // Remove type from old items
    for (final itemId in itemsToRemove) {
      final itemRef = _firestore.collection('item').doc(itemId);
      batch.update(itemRef, {
        'typeIds': FieldValue.arrayRemove([typeId])
      });
    }

    // Update the type's item count
    final typeRef = _firestore.collection(_collection).doc(typeId);
    final countChange = itemsToAdd.length - itemsToRemove.length;
    if (countChange != 0) {
      batch.update(typeRef, {
        'itemCount': FieldValue.increment(countChange)
      });
    }

    await batch.commit();
  }

  // Delete an item type
  Future<void> deleteItemType(String id) async {
    // First, remove this type from all items that have it
    final itemsQuery = await _firestore
        .collection('item')
        .where('typeIds', arrayContains: id)
        .get();
    
    final batch = _firestore.batch();
    
    for (final doc in itemsQuery.docs) {
      batch.update(doc.reference, {
        'typeIds': FieldValue.arrayRemove([id])
      });
    }

    // Delete the type
    batch.delete(_firestore.collection(_collection).doc(id));
    
    await batch.commit();
  }

  // Increment item count for a type
  Future<void> incrementItemCount(String typeId) async {
    await _firestore
        .collection(_collection)
        .doc(typeId)
        .update({'itemCount': FieldValue.increment(1)});
  }

  // Decrement item count for a type
  Future<void> decrementItemCount(String typeId) async {
    await _firestore
        .collection(_collection)
        .doc(typeId)
        .update({'itemCount': FieldValue.increment(-1)});
  }

  // Get item type by ID
  Future<ItemType?> getItemTypeById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) {
      return ItemType.fromFirestore(doc.data()!, doc.id);
    }
    return null;
  }

  // Check if type name already exists
  Future<bool> isTypeNameExists(String name) async {
    final query = await _firestore
        .collection(_collection)
        .where('name', isEqualTo: name.trim())
        .get();
    return query.docs.isNotEmpty;
  }

  // Get types by IDs
  Future<List<ItemType>> getTypesByIds(List<String> typeIds) async {
    if (typeIds.isEmpty) return [];

    final query = await _firestore
        .collection(_collection)
        .where(FieldPath.documentId, whereIn: typeIds)
        .get();

    return query.docs
        .map((doc) => ItemType.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  // Get items associated with a type
  Future<List<String>> getItemsForType(String typeId) async {
    final query = await _firestore
        .collection('item')
        .where('typeIds', arrayContains: typeId)
        .get();
    
    return query.docs.map((doc) => doc.id).toList();
  }
} 