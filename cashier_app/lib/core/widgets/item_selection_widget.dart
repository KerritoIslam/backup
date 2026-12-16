import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item.dart';
import '../../services/itemsdatabase.dart';

class ItemSelectionWidget extends StatefulWidget {
  final List<String> selectedItemIds;
  final Function(List<String>) onSelectionChanged;
  final bool showSearch;

  const ItemSelectionWidget({
    Key? key,
    required this.selectedItemIds,
    required this.onSelectionChanged,
    this.showSearch = true,
  }) : super(key: key);

  @override
  State<ItemSelectionWidget> createState() => _ItemSelectionWidgetState();
}

class _ItemSelectionWidgetState extends State<ItemSelectionWidget> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<Item> get _filteredItems {
    // This will be populated by the StreamBuilder
    return [];
  }

  void _toggleItemSelection(String itemId) {
    final newSelection = List<String>.from(widget.selectedItemIds);
    if (newSelection.contains(itemId)) {
      newSelection.remove(itemId);
    } else {
      newSelection.add(itemId);
    }
    widget.onSelectionChanged(newSelection);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search Bar
        if (widget.showSearch) ...[
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search items...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 16),
        ],

        // Items List using StreamBuilder
        StreamBuilder<QuerySnapshot>(
          stream: DatabaseService().items,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading items',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No items available',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            }

            // Convert documents to items
            final allItems = snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return Item(
                id: doc.id,
                title: data['Title'] as String? ?? '',
                buyprice: (data['BuyPrice'] as num?)?.toDouble(),
                sellprice: (data['SellPrice'] as num?)?.toDouble(),
                quantity: data['Quantity'] as int?,
                totalSoldQuantity: data['TotalSoldQuantity'] as int?,
                imageUrl: data['imageUrl'] as String?,
                typeIds: (data['typeIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
              );
            }).toList();

            // Filter items based on search query
            final filteredItems = _searchQuery.isEmpty
                ? allItems
                : allItems.where((item) =>
                    item.title.toLowerCase().contains(_searchQuery.toLowerCase())
                  ).toList();

            if (filteredItems.isEmpty && _searchQuery.isNotEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No items found',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Try adjusting your search',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              );
            }

            return Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: filteredItems.length,
                itemBuilder: (context, index) {
                  final item = filteredItems[index];
                  final isSelected = widget.selectedItemIds.contains(item.id);
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 4),
                    color: isSelected 
                        ? Theme.of(context).primaryColor.withOpacity(0.1)
                        : null,
                    child: CheckboxListTile(
                      value: isSelected,
                      onChanged: (value) => _toggleItemSelection(item.id),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quantity: ${item.quantity ?? 0}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      secondary: item.imageUrl != null && item.imageUrl!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.network(
                                item.imageUrl!,
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 20,
                                      color: Colors.grey[400],
                                    ),
                                  );
                                },
                              ),
                            )
                          : Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Icon(
                                Icons.inventory_2_outlined,
                                size: 20,
                                color: Colors.grey[400],
                              ),
                            ),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  );
                },
              ),
            );
          },
        ),

        // Selection Summary
        if (widget.selectedItemIds.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).primaryColor.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${widget.selectedItemIds.length} item${widget.selectedItemIds.length == 1 ? '' : 's'} selected',
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => widget.onSelectionChanged([]),
                  child: const Text('Clear All'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A single-item picker for use in modal bottom sheets.
class SingleItemPicker extends StatefulWidget {
  final void Function(Item)? onItemPicked;
  const SingleItemPicker({Key? key, this.onItemPicked}) : super(key: key);

  @override
  State<SingleItemPicker> createState() => _SingleItemPickerState();
}

class _SingleItemPickerState extends State<SingleItemPicker> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'بحث عن منتج...'
                    ,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: DatabaseService().items,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('خطأ: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('لا توجد منتجات'));
                  }
                  final allItems = snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return Item(
                      id: doc.id,
                      title: data['Title'] as String? ?? '',
                      buyprice: (data['BuyPrice'] as num?)?.toDouble(),
                      sellprice: (data['SellPrice'] as num?)?.toDouble(),
                      quantity: data['Quantity'] as int?,
                      totalSoldQuantity: data['TotalSoldQuantity'] as int?,
                      imageUrl: data['imageUrl'] as String?,
                      typeIds: (data['typeIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
                    );
                  }).toList();
                  final filtered = _searchQuery.isEmpty
                      ? allItems
                      : allItems.where((item) => item.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
                  if (filtered.isEmpty) {
                    return const Center(child: Text('لا توجد نتائج'));
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return ListTile(
                        leading: item.imageUrl != null && item.imageUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: Image.network(
                                  item.imageUrl!,
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 40,
                                      height: 40,
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.image_not_supported_outlined, size: 20, color: Colors.grey),
                                    );
                                  },
                                ),
                              )
                            : Container(
                                width: 40,
                                height: 40,
                                color: Colors.grey[200],
                                child: const Icon(Icons.inventory_2_outlined, size: 20, color: Colors.grey),
                              ),
                        title: Text(item.title),
                        subtitle: item.quantity != null ? Text('المخزون: ${item.quantity}') : null,
                        onTap: () {
                          if (widget.onItemPicked != null) {
                            widget.onItemPicked!(item);
                          }
                          Navigator.pop(context, item);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
} 