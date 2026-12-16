import 'package:cashier/services/itemsdatabase.dart';
import 'package:cashier/core/models/item_type.dart';
import 'package:cashier/core/services/item_types_service.dart';
import 'package:cashier/core/constants/icon_constants.dart';
import 'package:flutter/material.dart';

class AddItems extends StatefulWidget {
  const AddItems({super.key});

  @override
  State<AddItems> createState() => _AddItemsState();
}

class _AddItemsState extends State<AddItems> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _buyPriceController = TextEditingController();
  final _sellPriceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _loading = false;
  String? _currentImageUrl;
  bool _isUploadingImage = false;
  final ItemTypesService _itemTypesService = ItemTypesService();
  List<ItemType> _itemTypes = [];
  List<String> _selectedTypeIds = [];

  @override
  void initState() {
    super.initState();
    // Add a test image URL for testing
    _imageUrlController.text = 'https://picsum.photos/200/200';
    _loadItemTypes();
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

  @override
  void dispose() {
    _titleController.dispose();
    _buyPriceController.dispose();
    _sellPriceController.dispose();
    _quantityController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة منتج'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'اسم المنتج',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال اسم المنتج';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _buyPriceController,
                decoration: const InputDecoration(
                  labelText: 'سعر الشراء',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                  suffixText: 'دج',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال سعر الشراء';
                  }
                  if (double.tryParse(value) == null) {
                    return 'يرجى إدخال رقم صحيح';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _sellPriceController,
                decoration: const InputDecoration(
                  labelText: 'سعر البيع',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.sell),
                  suffixText: 'دج',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال سعر البيع';
                  }
                  if (double.tryParse(value) == null) {
                    return 'يرجى إدخال رقم صحيح';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'الكمية',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال الكمية';
                  }
                  if (int.tryParse(value) == null) {
                    return 'يرجى إدخال رقم صحيح';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'رابط الصورة (اختياري)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.image),
                  helperText: 'أو استخدم الأزرار أعلاه لرفع صورة',
                ),
              ),
              const SizedBox(height: 16),
              // Item types selection
              if (_itemTypes.isNotEmpty) ...[
                Text(
                  'أنواع المنتج (اختياري)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _itemTypes.map((type) {
                    final isSelected = _selectedTypeIds.contains(type.id);
                    return FilterChip(
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedTypeIds.add(type.id);
                          } else {
                            _selectedTypeIds.remove(type.id);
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
                const SizedBox(height: 16),
              ],
              // Image preview and upload section
              Container(
                width: double.infinity,
                child: Column(
                  children: [
                    if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty)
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
                            _currentImageUrl!,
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
                            onPressed: _isUploadingImage ? null : () async {
                              setState(() {
                                _isUploadingImage = true;
                              });
                              try {
                                final imageUrl = await DatabaseService().pickAndUploadImage();
                                if (imageUrl != null) {
                                  setState(() {
                                    _currentImageUrl = imageUrl;
                                    _imageUrlController.text = imageUrl;
                                  });
                                }
                              } finally {
                                setState(() {
                                  _isUploadingImage = false;
                                });
                              }
                            },
                            icon: _isUploadingImage 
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
                            onPressed: _isUploadingImage ? null : () async {
                              setState(() {
                                _isUploadingImage = true;
                              });
                              try {
                                final imageUrl = await DatabaseService().pickAndUploadImageFromCamera();
                                if (imageUrl != null) {
                                  setState(() {
                                    _currentImageUrl = imageUrl;
                                    _imageUrlController.text = imageUrl;
                                  });
                                }
                              } finally {
                                setState(() {
                                  _isUploadingImage = false;
                                });
                              }
                            },
                            icon: _isUploadingImage 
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
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _loading ? null : _addItem,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'إضافة المنتج',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addItem() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      await DatabaseService().addItem(
        title: _titleController.text,
        buyprice: double.tryParse(_buyPriceController.text),
        sellprice: double.tryParse(_sellPriceController.text),
        quantity: int.tryParse(_quantityController.text),
        totalSoldQuantity: 0,
        imageUrl: _imageUrlController.text.isEmpty ? null : _imageUrlController.text,
        typeIds: _selectedTypeIds,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إضافة المنتج بنجاح')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }
} 