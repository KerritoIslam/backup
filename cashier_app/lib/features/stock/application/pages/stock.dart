import 'package:cashier/core/models/item.dart';
import 'package:cashier/core/models/item_type.dart';
import 'package:cashier/core/services/item_types_service.dart';
import 'package:cashier/core/services/migration_service.dart';
import 'package:cashier/core/widgets/type_filter_widget.dart';
import 'package:cashier/core/widgets/type_form_dialog.dart';
import 'package:cashier/core/constants/icon_constants.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:cashier/features/items/application/pages/add_items.dart';
import 'package:cashier/features/items/application/pages/add_item_page.dart';
import '../controllers/type_form_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Stock extends StatefulWidget {
  const Stock({super.key});

  @override
  State<Stock> createState() => _StockState();
}

class _StockState extends State<Stock> with TickerProviderStateMixin {
  bool loading = false;
  final ItemTypesService _itemTypesService = ItemTypesService();
  final MigrationService _migrationService = MigrationService();
  List<String> _selectedTypeIds = [];
  List<ItemType> _itemTypes = [];
  final DatabaseService _databaseService = DatabaseService();
  final TypeFormController _typeFormController = TypeFormController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      // Force rebuild when tab changes
      setState(() {});
    });
    _loadItemTypes();
    _checkAndRunMigration();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _typeFormController.dispose();
    super.dispose();
  }

  Future<void> _loadItemTypes() async {
    try {
      _itemTypesService.getItemTypes().listen((types) {
        if (mounted) {
          setState(() {
            _itemTypes = types;
          });
        }
      });
    } catch (e) {
      print('Error loading item types: $e');
    }
  }

  Future<void> _checkAndRunMigration() async {
    try {
      await _migrationService.runMigrationIfNeeded();
    } catch (e) {
      print('Migration check failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('المخزن'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'المنتجات', icon: Icon(Icons.inventory_2)),
            Tab(text: 'أنواع المنتجات', icon: Icon(Icons.category)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/stock/additem');
            },
            icon: const Icon(Icons.add),
            tooltip: 'إضافة منتج',
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 1 
          ? FloatingActionButton.extended(
              onPressed: _showCreateTypeDialog,
              icon: const Icon(Icons.add),
              label: const Text('إضافة نوع'),
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            )
          : null,
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildItemsTab(colorScheme),
          _buildItemTypesTab(),
        ],
      ),
    );
  }

  Widget _buildItemsTab(ColorScheme colorScheme) {
    return Column(
      children: [
        // Type filter widget
        TypeFilterWidget(
          itemTypes: _itemTypes,
          selectedTypeIds: _selectedTypeIds,
          onSelectionChanged: (selectedIds) {
            setState(() {
              _selectedTypeIds = selectedIds;
            });
          },
          onAddNewType: _showCreateTypeDialog,
        ),
        // Items list
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
        stream: DatabaseService().items,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('خطأ: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد منتجات في المخزن',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'اضغط على زر الإضافة لإضافة منتج جديد',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            );
          }

              // Filter items based on selected types
              final filteredDocs = snapshot.data!.docs.where((doc) {
                if (_selectedTypeIds.isEmpty) return true;
                final data = doc.data() as Map<String, dynamic>;
                final itemTypeIds = (data['typeIds'] as List<dynamic>?)?.cast<String>() ?? [];
                return itemTypeIds.any((id) => _selectedTypeIds.contains(id));
              }).toList();

              // Sort filteredDocs by item name (case-insensitive)
              filteredDocs.sort((a, b) {
                final aName = (a.data() as Map<String, dynamic>)['Title']?.toString().toLowerCase() ?? '';
                final bName = (b.data() as Map<String, dynamic>)['Title']?.toString().toLowerCase() ?? '';
                return aName.compareTo(bName);
              });

              if (filteredDocs.isEmpty && _selectedTypeIds.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.filter_list_off,
                        size: 64,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد منتجات في الأنواع المحددة',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedTypeIds = [];
                          });
                        },
                        child: const Text('إظهار جميع المنتجات'),
                      ),
                    ],
                  ),
                );
              }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
                itemCount: filteredDocs.length,
            itemBuilder: (context, index) {
                  final doc = filteredDocs[index];
                  final data = doc.data() as Map<String, dynamic>;
                  
              final item = Item(
                id: doc.id,
                    title: data['Title'] as String? ?? '',
                    buyprice: (data['BuyPrice'] as num?)?.toDouble(),
                    sellprice: (data['SellPrice'] as num?)?.toDouble(),
                    quantity: data['Quantity'] as int?,
                    totalSoldQuantity: data['TotalSoldQuantity'] as int?,
                imageUrl: _getImageUrl(doc),
                    // Safely access typeIds field with fallback for existing documents
                    typeIds: (data['typeIds'] as List<dynamic>?)?.cast<String>() ?? [],
              );

              return _buildStockItemCard(context, item, colorScheme);
            },
          );
        },
      ),
        ),
      ],
    );
  }

  Widget _buildItemTypesTab() {
    return StreamBuilder<List<ItemType>>(
      stream: _itemTypesService.getItemTypes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'خطأ في تحميل أنواع المنتجات',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        final itemTypes = snapshot.data ?? [];

        if (itemTypes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.category_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'لا توجد أنواع منتجات بعد',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'أنشئ أول نوع منتج للبدء',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _showCreateTypeDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('إنشاء أول نوع'),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: itemTypes.length,
          itemBuilder: (context, index) {
            final itemType = itemTypes[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  child: Icon(
                    IconConstants.getIconByName(itemType.iconName),
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                title: Text(
                  itemType.name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  '${itemType.itemCount} منتج${itemType.itemCount == 1 ? '' : ''}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _showEditTypeDialog(itemType),
                      icon: const Icon(Icons.edit, size: 20),
                      tooltip: 'تعديل',
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _showDeleteTypeDialog(itemType),
                      icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                      tooltip: 'حذف',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStockItemCard(BuildContext context, Item item, ColorScheme colorScheme) {
    final isLowStock = (item.quantity ?? 0) < 10;
    final isOutOfStock = (item.quantity ?? 0) <= 0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: item.imageUrl != null && item.imageUrl!.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.imageUrl!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              )
            : Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
        title: Text(
          item.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'سعر الشراء: ${item.buyprice ?? 0} دج',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            Text(
              'سعر البيع: ${item.sellprice ?? 0} دج',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 16,
                  color: isOutOfStock 
                      ? colorScheme.error 
                      : isLowStock 
                          ? colorScheme.tertiary 
                          : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                  'الكمية: ${item.quantity ?? 0}',
                  style: TextStyle(
                    color: isOutOfStock 
                        ? colorScheme.error 
                        : isLowStock 
                            ? colorScheme.tertiary 
                            : colorScheme.onSurfaceVariant,
                    fontWeight: isOutOfStock || isLowStock ? FontWeight.bold : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (item.totalSoldQuantity != null && item.totalSoldQuantity! > 0)
              Text(
                'إجمالي المبيعات: ${item.totalSoldQuantity}',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            // Display item types
            if (item.typeIds.isNotEmpty)
              Wrap(
                spacing: 4,
                children: item.typeIds.map((typeId) {
                  final type = _itemTypes.firstWhere(
                    (t) => t.id == typeId,
                    orElse: () => ItemType(
                      id: typeId,
                      name: 'Unknown',
                      iconName: 'category',
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                    ),
                  );
                  return Chip(
                    label: Text(
                      type.name,
                      style: const TextStyle(fontSize: 10),
                    ),
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    labelStyle: TextStyle(
                      color: Theme.of(context).primaryColor,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit_rounded, color: colorScheme.primary),
              onPressed: () => _showEditDialog(context, item),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: colorScheme.error),
              onPressed: () => _showDeleteDialog(context, item),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteTypeDialog(ItemType itemType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف نوع المنتج'),
        content: Text(
          'هل أنت متأكد من حذف "${itemType.name}"؟ لا يمكن التراجع عن هذا الإجراء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await _itemTypesService.deleteItemType(itemType.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم حذف نوع المنتج بنجاح'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('خطأ في حذف نوع المنتج: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, Item item) {
    final colorScheme = Theme.of(context).colorScheme;
    final titleController = TextEditingController(text: item.title);
    final buyPriceController = TextEditingController(text: '${item.buyprice ?? 0}');
    final sellPriceController = TextEditingController(text: '${item.sellprice ?? 0}');
    final quantityController = TextEditingController(text: '${item.quantity ?? 0}');
    final imageUrlController = TextEditingController(text: item.imageUrl ?? '');
    String? currentImageUrl = item.imageUrl;
    bool isUploadingImage = false;
    List<String> selectedTypeIds = List.from(item.typeIds);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
        return AlertDialog(
          title: Text(
            'تعديل المنتج',
            style: TextStyle(color: colorScheme.onSurface),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                    // Image preview and upload section
                    Container(
                      width: double.infinity,
                      child: Column(
                        children: [
                          if (currentImageUrl != null && currentImageUrl!.isNotEmpty)
                            Container(
                              width: 120,
                              height: 120,
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: colorScheme.outline),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  currentImageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: colorScheme.surfaceVariant,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.image_not_supported_outlined,
                                        color: colorScheme.onSurfaceVariant,
                                        size: 40,
                                      ),
                                    );
                                  },
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: colorScheme.surfaceVariant,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          value: loadingProgress.expectedTotalBytes != null
                                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                              : null,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: isUploadingImage ? null : () async {
                                    setState(() {
                                      isUploadingImage = true;
                                    });
                                    try {
                                      final imageUrl = await DatabaseService().pickAndUploadImage();
                                      if (imageUrl != null) {
                                        setState(() {
                                          currentImageUrl = imageUrl;
                                          imageUrlController.text = imageUrl;
                                        });
                                      }
                                    } finally {
                                      setState(() {
                                        isUploadingImage = false;
                                      });
                                    }
                                  },
                                  icon: isUploadingImage 
                                      ? SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : Icon(Icons.photo_library),
                                  label: Text('معرض الصور'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: isUploadingImage ? null : () async {
                                    setState(() {
                                      isUploadingImage = true;
                                    });
                                    try {
                                      final imageUrl = await DatabaseService().pickAndUploadImageFromCamera();
                                      if (imageUrl != null) {
                                        setState(() {
                                          currentImageUrl = imageUrl;
                                          imageUrlController.text = imageUrl;
                                        });
                                      }
                                    } finally {
                                      setState(() {
                                        isUploadingImage = false;
                                      });
                                    }
                                  },
                                  icon: isUploadingImage 
                                      ? SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : Icon(Icons.camera_alt),
                                  label: Text('الكاميرا'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'اسم المنتج',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: buyPriceController,
                  decoration: const InputDecoration(
                    labelText: 'سعر الشراء',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: sellPriceController,
                  decoration: const InputDecoration(
                    labelText: 'سعر البيع',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: quantityController,
                  decoration: const InputDecoration(
                    labelText: 'الكمية',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: imageUrlController,
                  decoration: const InputDecoration(
                    labelText: 'رابط الصورة (اختياري)',
                    border: OutlineInputBorder(),
                    helperText: 'أو استخدم الأزرار أعلاه لرفع صورة',
                  ),
                ),
                    const SizedBox(height: 16),
                // Item types selection
                if (_itemTypes.isNotEmpty) ...[
                  Text(
                    'أنواع المنتج',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _itemTypes.map((type) {
                      final isSelected = selectedTypeIds.contains(type.id);
                      return FilterChip(
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              selectedTypeIds.add(type.id);
                            } else {
                              selectedTypeIds.remove(type.id);
                            }
                          });
                        },
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              IconConstants.getIconByName(type.iconName),
                              size: 16,
                              color: isSelected ? Colors.white : Theme.of(context).primaryColor,
                            ),
                            const SizedBox(width: 4),
                            Text(type.name),
                          ],
                        ),
                        selectedColor: Theme.of(context).primaryColor,
                        checkmarkColor: Colors.white,
                      );
                    }).toList(),
                    ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'الغاء',
                style: TextStyle(color: colorScheme.primary),
              ),
            ),
            TextButton(
              onPressed: () async {
                try {
                  await DatabaseService().updateItem(
                    id: item.id,
                    title: titleController.text,
                    buyprice: double.tryParse(buyPriceController.text),
                    sellprice: double.tryParse(sellPriceController.text),
                    quantity: int.tryParse(quantityController.text),
                    totalSoldQuantity: item.totalSoldQuantity,
                        imageUrl: imageUrlController.text.isEmpty ? null : imageUrlController.text,
                    typeIds: selectedTypeIds,
                  );
                  Navigator.of(context).pop();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم تحديث المنتج بنجاح')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('خطأ: $e')),
                    );
                  }
                }
              },
              child: Text(
                'حفظ',
                style: TextStyle(color: colorScheme.primary),
              ),
            ),
          ],
            );
          },
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context, Item item) {
    final colorScheme = Theme.of(context).colorScheme;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'حذف المنتج',
            style: TextStyle(color: colorScheme.onSurface),
          ),
          content: Text(
            'هل تريد حذف المنتج "${item.title}"؟',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'الغاء',
                style: TextStyle(color: colorScheme.primary),
              ),
            ),
            TextButton(
              onPressed: () async {
                try {
                  await DatabaseService().deleteItem(item.id);
                  Navigator.of(context).pop();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حذف المنتج بنجاح')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('خطأ: $e')),
                    );
                  }
                }
              },
              child: Text(
                'حذف',
                style: TextStyle(color: colorScheme.error),
              ),
            ),
          ],
        );
      },
    );
  }

  String? _getImageUrl(DocumentSnapshot doc) {
    try {
      final data = doc.data() as Map<String, dynamic>?;
      if (data != null && data.containsKey('imageUrl')) {
        final imageUrl = data['imageUrl'] as String?;
        return imageUrl?.isNotEmpty == true ? imageUrl : null;
      }
    } catch (e) {
      // If there's any error accessing the field, return null
      print('Error accessing imageUrl: $e');
    }
    return null;
  }

  void _showCreateTypeDialog() {
    _typeFormController.setEditingType(null);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => TypeFormDialog(
        onSubmit: _handleTypeFormSubmit,
        isLoading: _typeFormController.isLoading,
      ),
    );
  }

  void _showEditTypeDialog(ItemType itemType) {
    _typeFormController.setEditingType(itemType);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => TypeFormDialog(
        itemType: itemType,
        onSubmit: _handleTypeFormSubmit,
        isLoading: _typeFormController.isLoading,
      ),
    );
  }

  Future<void> _handleTypeFormSubmit(String name, String iconName, List<String> itemIds) async {
    // Update the controller with the values from the dialog
    _typeFormController.nameController.text = name;
    _typeFormController.selectedIconName = iconName;
    _typeFormController.setSelectedItems(itemIds);
    
    final success = await _typeFormController.submitForm();
    
    if (success) {
      if (mounted) {
        // If this was a new type creation (not editing), automatically select it
        if (_typeFormController.editingType == null) {
          // Wait a moment for the stream to update, then find and select the new type
          Future.delayed(const Duration(milliseconds: 800), () {
            if (mounted) {
              // Find the newly created type by matching name and icon
              final newType = _itemTypes.where((type) => 
                type.name == name && type.iconName == iconName
              ).lastOrNull;
              
              if (newType != null) {
                setState(() {
                  _selectedTypeIds = [newType.id];
                });
                
                // Show a brief message that the type was auto-selected
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم إنشاء نوع "$name" وتم تحديده تلقائياً'),
                    backgroundColor: Colors.blue,
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              }
            }
          });
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _typeFormController.editingType != null 
                ? 'تم تحديث نوع المنتج بنجاح' 
                : 'تم إنشاء نوع المنتج بنجاح'
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_typeFormController.errorMessage ?? 'حدث خطأ ما'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }
} 