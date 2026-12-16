import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/core/models/item.dart';
import 'package:cashier/core/models/item_type.dart';
import 'package:cashier/core/services/item_types_service.dart';
import 'package:cashier/core/constants/icon_constants.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:cashier/services/statedatabase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cashier/features/auth/application/bloc/auth_bloc.dart';
import 'package:cashier/features/auth/application/bloc/auth_state.dart';

class Income extends StatefulWidget {
  const Income({super.key});

  @override
  State<Income> createState() => _IncomeState();
}

class _IncomeState extends State<Income> {
  final ValueNotifier<List<Item>> cartNotifier = ValueNotifier([]);
  final ValueNotifier<double> paidAmountNotifier = ValueNotifier(0.0);
  double total = 0;
  bool loading = false;

  // New state for view mode and search
  bool isGridView = false;
  String searchQuery = '';
  TextEditingController searchController = TextEditingController();

  // Add type filtering state
  List<ItemType> _itemTypes = [];
  List<String> _selectedTypeIds = [];
  final ItemTypesService _itemTypesService = ItemTypesService();

  // Add a ScrollController for the items list/grid
  final ScrollController _itemsScrollController = ScrollController();

  // Controller and focus node for paid amount
  final TextEditingController _paidController = TextEditingController();
  final FocusNode _paidFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _paidController.text = '';
    _loadItemTypes();
  }

  @override
  void dispose() {
    searchController.dispose();
    _paidController.dispose();
    _paidFocusNode.dispose();
    _itemsScrollController.dispose();
    cartNotifier.dispose();
    paidAmountNotifier.dispose();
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            // Search bar
            Expanded(
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'بحث عن منتج...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                  isDense: true,
                ),
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(width: 8),
            // View toggle button
            IconButton(
              icon: Icon(isGridView ? Icons.view_list : Icons.grid_view_rounded),
              tooltip: isGridView ? 'عرض قائمة' : 'عرض شبكة',
              onPressed: () {
                setState(() {
                  isGridView = !isGridView;
                });
              },
            ),
            // Filter button
            IconButton(
              icon: Stack(
                children: [
                  Icon(Icons.filter_list),
                  if (_selectedTypeIds.isNotEmpty)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 12,
                          minHeight: 12,
                        ),
                        child: Text(
                          '${_selectedTypeIds.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              tooltip: _selectedTypeIds.isEmpty ? 'تصفية' : 'تصفية (${_selectedTypeIds.length} نوع محدد)',
              onPressed: () {
                _showTypeFilterDialog();
              },
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: Column(
              children: [
          // Active filters indicator
          if (_selectedTypeIds.isNotEmpty || searchQuery.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: colorScheme.surfaceVariant,
              child: Row(
                children: [
                  Icon(
                    Icons.filter_alt,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        if (searchQuery.isNotEmpty)
                          Chip(
                            label: Text('بحث: "$searchQuery"'),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () {
                              setState(() {
                                searchQuery = '';
                                searchController.clear();
                              });
                            },
                            backgroundColor: colorScheme.primaryContainer,
                            labelStyle: TextStyle(color: colorScheme.onPrimaryContainer),
                          ),
                        ..._selectedTypeIds.map((typeId) {
                          final type = _itemTypes.firstWhere(
                            (t) => t.id == typeId,
                            orElse: () => ItemType(
                              id: typeId, 
                              name: 'غير معروف', 
                              iconName: 'help',
                              createdAt: DateTime.now(),
                              updatedAt: DateTime.now(),
                            ),
                          );
                          return Chip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  IconConstants.getIconByName(type.iconName),
                                  size: 14,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                                const SizedBox(width: 4),
                                Text(type.name),
                              ],
                            ),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () {
                              setState(() {
                                _selectedTypeIds.remove(typeId);
                              });
                            },
                            backgroundColor: colorScheme.primaryContainer,
                            labelStyle: TextStyle(color: colorScheme.onPrimaryContainer),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        searchQuery = '';
                        searchController.clear();
                        _selectedTypeIds.clear();
                      });
                    },
                    child: const Text('مسح الكل'),
                  ),
                ],
              ),
            ),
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
                        return const Center(child: Text('لا توجد منتجات'));
                      }

                // Convert docs to items and filter by search and type
                      final items = snapshot.data!.docs.map((doc) => Item(
                        id: doc.id,
                        title: doc['Title'] as String,
                        buyprice: (doc['BuyPrice'] as num?)?.toDouble(),
                        sellprice: (doc['SellPrice'] as num?)?.toDouble(),
                        quantity: doc['Quantity'] as int?,
                        totalSoldQuantity: doc['TotalSoldQuantity'] as int?,
                        imageUrl: _getImageUrl(doc),
                        typeIds: (doc['typeIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
                      )).where((item) {
                        // Filter by search query
                        final matchesSearch = item.title.toLowerCase().contains(searchQuery.toLowerCase());
                        // Filter by selected types
                        final matchesType = _selectedTypeIds.isEmpty || 
                            item.typeIds.any((typeId) => _selectedTypeIds.contains(typeId));
                        return matchesSearch && matchesType;
                      }).toList()
                      // Sort by name (case-insensitive)
                      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

                // Show message if no items match the filters
                if (items.isEmpty) {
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
                          'لا توجد منتجات تطابق المعايير المحددة',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        if (searchQuery.isNotEmpty || _selectedTypeIds.isNotEmpty)
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                searchQuery = '';
                                searchController.clear();
                                _selectedTypeIds.clear();
                              });
                            },
                            child: const Text('مسح جميع الفلاتر'),
                          ),
                      ],
                    ),
                  );
                }

                      if (isGridView) {
                        // Grid view: 2 columns, bigger images, flexible height
                        return GridView.builder(
                    controller: _itemsScrollController,
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 240,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                      childAspectRatio: 0.5,
                          ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return _buildGridItemCard(context, item, colorScheme);
                          },
                        );
                      } else {
                        // List view
                  return ValueListenableBuilder<List<Item>>(
                    valueListenable: cartNotifier,
                    builder: (context, cart, _) {
                        return ListView.builder(
                        controller: _itemsScrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                          final cartItem = cart.firstWhere(
                            (c) => c.id == item.id,
                            orElse: () => Item(id: item.id, title: item.title),
                          );
                          final currentQty = cartItem.soldQuantity ?? 0;
                          return ItemCard(
                            item: item,
                            currentQty: currentQty,
                            onAdd: () {
                              _addToCart(item);
                            },
                            onRemove: () {
                              _removeFromCart(item);
                  },
                            onEdit: (newQty) {
                              _setCartItemQuantity(item, newQty);
                            },
                            colorScheme: colorScheme,
                          );
                        },
                      );
                    },
                    );
                }
                  },
                ),
          ),
          // Always show the bottom section, but rebuild it when cart changes
          ValueListenableBuilder<List<Item>>(
            valueListenable: cartNotifier,
            builder: (context, cart, _) {
              return _buildCartSection(context, colorScheme);
            },
            ),
          ],
      ),
    );
  }

  Widget _buildCartSection(BuildContext context, ColorScheme colorScheme) {
    return ValueListenableBuilder<double>(
      valueListenable: paidAmountNotifier,
      builder: (context, paidAmount, _) {
        // Ensure the controller text matches the paidAmount
        if (!_paidFocusNode.hasFocus) {
          final shouldBe = paidAmount == 0 ? '' : paidAmount.toString();
          if (_paidController.text != shouldBe) {
            _paidController.text = shouldBe;
          }
        }
        
        bool setToTotal = paidAmount == total;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'المجموع: $total دج',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
                  Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: TextField(
                          controller: _paidController,
                          focusNode: _paidFocusNode,
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            final newAmount = double.tryParse(val) ?? 0;
                            paidAmountNotifier.value = newAmount;
                          },
                          decoration: const InputDecoration(
                            labelText: 'المدفوع',
                            border: OutlineInputBorder(),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: Icon(setToTotal ? Icons.check_box : Icons.check_box_outline_blank),
                        tooltip: setToTotal ? 'تعيين إلى 0' : 'تعيين إلى المجموع',
                        onPressed: () {
                          if (setToTotal) {
                            paidAmountNotifier.value = 0;
                            _paidController.text = '';
                          } else {
                            paidAmountNotifier.value = total;
                            _paidController.text = total.toString();
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'المتبقي: ${(total - paidAmount).toStringAsFixed(2)} دج',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: (total - paidAmount) > 0 ? colorScheme.error : colorScheme.primary,
                    ),
                  ),
                  Row(
                    children: [
                      SizedBox(
                        width: 100,
                        child: ElevatedButton(
                          onPressed: cartNotifier.value.isEmpty || loading
                              ? null
                              : () => _showPurchaseDialog(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                            textStyle: TextStyle(fontSize: 14),
                          ),
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                              : const Text('شراء'),
                        ),
                      ),
                    ],
              ),
            ],
          ),
        ],
      ),
    );
      },
    );
  }

  void _addToCart(Item item) {
    final cart = List<Item>.from(cartNotifier.value);
      final existingIndex = cart.indexWhere((cartItem) => cartItem.id == item.id);
      if (existingIndex != -1) {
        cart[existingIndex] = cart[existingIndex].copyWith(
          soldQuantity: (cart[existingIndex].soldQuantity ?? 0) + 1,
        );
      } else {
        cart.add(item.copyWith(soldQuantity: 1));
      }
    cartNotifier.value = cart;
      _calculateTotal();
  }

  void _removeFromCart(Item item) {
    final cart = List<Item>.from(cartNotifier.value);
      final existingIndex = cart.indexWhere((cartItem) => cartItem.id == item.id);
      if (existingIndex != -1) {
        final currentQuantity = cart[existingIndex].soldQuantity ?? 0;
        if (currentQuantity > 1) {
          cart[existingIndex] = cart[existingIndex].copyWith(
            soldQuantity: currentQuantity - 1,
          );
        } else {
          cart.removeAt(existingIndex);
        }
      }
    cartNotifier.value = cart;
      _calculateTotal();
  }

  void _setCartItemQuantity(Item item, int qty) {
    final cart = List<Item>.from(cartNotifier.value);
    final existingIndex = cart.indexWhere((cartItem) => cartItem.id == item.id);
    if (existingIndex != -1) {
      if (qty > 0) {
        cart[existingIndex] = cart[existingIndex].copyWith(soldQuantity: qty);
      } else {
        cart.removeAt(existingIndex);
      }
    } else if (qty > 0) {
      cart.add(item.copyWith(soldQuantity: qty));
    }
    cartNotifier.value = cart;
    _calculateTotal();
  }

  void _calculateTotal() {
    final cart = cartNotifier.value;
    total = cart.fold(0, (sum, item) {
      return sum + ((item.buyprice ?? 0) * (item.soldQuantity ?? 0));
    });
    _updatePaidAmount();
  }

  // Update paid amount when total changes
  void _updatePaidAmount() {
    if (!_paidFocusNode.hasFocus && paidAmountNotifier.value == 0 && total > 0) {
      paidAmountNotifier.value = total;
      _paidController.text = total.toString();
    }
  }

  void _showPurchaseDialog() {
    final colorScheme = Theme.of(context).colorScheme;
    final paymentController = TextEditingController(text: paidAmountNotifier.value.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'إتمام الشراء',
            style: TextStyle(color: colorScheme.onSurface),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'المجموع: $total دج',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: paymentController,
                decoration: const InputDecoration(
                  labelText: 'المبلغ المدفوع',
                  border: OutlineInputBorder(),
                  suffixText: 'دج',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  // Update the dialog to show rest amount
                  setState(() {});
                },
              ),
              const SizedBox(height: 8),
              Builder(
                builder: (context) {
                  final payment = double.tryParse(paymentController.text) ?? 0;
                  final rest = total - payment;
                  return Text(
                    'المتبقي: ${rest.toStringAsFixed(2)} دج',
                    style: TextStyle(
                      fontSize: 14,
                      color: rest > 0 ? colorScheme.error : colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ],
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
              onPressed: () {
                final payment = double.tryParse(paymentController.text) ?? 0;
                // Update the shared paid amount state
                paidAmountNotifier.value = payment;
                Navigator.of(context).pop();
                _completePurchase(payment);
              },
              child: Text(
                'تأكيد',
                style: TextStyle(color: colorScheme.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _completePurchase(double payment) async {
    if (cartNotifier.value.isEmpty) return;

    setState(() {
      loading = true;
    });

    try {
      // Update item quantities in Firebase
      for (final item in cartNotifier.value) {
        final newQuantity = (item.quantity ?? 0) + (item.soldQuantity ?? 0);
        await DatabaseService().updateItem(
          id: item.id,
          title: item.title,
          buyprice: item.buyprice,
          sellprice: item.sellprice,
          quantity: newQuantity,
          totalSoldQuantity: item.totalSoldQuantity,
          imageUrl: item.imageUrl,
        );
      }

      // Add to history
      // Get current user from AuthBloc state
      final authState = context.read<AuthBloc>().state;
      AppUser? currentUser;
      
      if (authState is Authenticated) {
        // Convert UserEntity to AppUser for compatibility
        currentUser = AppUser(
          uid: authState.user.uid,
          name: authState.user.name,
          role: authState.user.role,
          date: authState.user.date != null ? Timestamp.fromDate(authState.user.date!) : null,
          totalIncome: authState.user.totalIncome,
        );
      }
      
      print('Income: authState=$authState, currentUser=$currentUser, cartItems=${cartNotifier.value.length}');
      
      // Always save to history, even if user is null
      final userName = currentUser?.name ?? 'مستخدم غير معروف';
      
      // Verify cart has items before saving to history
      if (cartNotifier.value.isEmpty) {
        print('Income: Cart is empty, skipping history save');
      } else {
        print('Income: Calling addtohistory with userName=$userName, total=$total, payment=$payment');
        print('Income: Cart items: ${cartNotifier.value.map((item) => '${item.title} x${item.soldQuantity}').join(', ')}');
        
        try {
        await StatsDatabase().addtohistory(
            userName,
          'شراء',
            cartNotifier.value,
          total,
            payment,
          DateTime.now(),
            isSell: false,
          );
          print('Income: addtohistory completed successfully');
          
          // Show success message for history save
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم حفظ العملية في السجل'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        } catch (e) {
          print('Income: Error in addtohistory: $e');
          // Show error message but don't fail the entire purchase
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم الشراء ولكن فشل في حفظ السجل: $e'),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
      }

      // Show success snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تمت عملية الشراء بنجاح'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.green,
          ),
        );
      }

      setState(() {
        cartNotifier.value.clear();
        total = 0;
        paidAmountNotifier.value = 0;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  String? _getImageUrl(DocumentSnapshot doc) {
    try {
      final data = doc.data() as Map<String, dynamic>?;
      if (data != null && data.containsKey('imageUrl')) {
        return data['imageUrl'] as String?;
      }
    } catch (e) {
      // If there's any error accessing the field, return null
    }
    return null;
  }

  Widget _buildGridItemCard(BuildContext context, Item item, ColorScheme colorScheme) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _addToCart(item),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Fixed size image at the top
              item.imageUrl != null && item.imageUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        item.imageUrl!,
                        width: double.infinity,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 120,
                            color: colorScheme.surfaceVariant,
                            child: Icon(Icons.image_not_supported_outlined, color: colorScheme.onSurfaceVariant, size: 48),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 120,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        },
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 120,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.inventory_2_outlined, color: colorScheme.onSurfaceVariant, size: 48),
                    ),
              const SizedBox(height: 8),
              Text(
                item.title,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: colorScheme.onSurface),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                'سعر الشراء: ${item.buyprice ?? 0} دج',
                style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 15),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 16, color: colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'الكمية: ${item.quantity ?? 0}',
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              StatefulBuilder(
                builder: (context, setLocalState) {
                  final cartItem = cartNotifier.value.firstWhere(
                    (c) => c.id == item.id,
                    orElse: () => Item(id: item.id, title: item.title),
                  );
                  final currentQty = cartItem.soldQuantity ?? 0;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(Icons.remove_circle_outline, color: colorScheme.primary),
                        onPressed: currentQty > 0
                            ? () {
                                _removeFromCart(item);
                                setLocalState(() {});
                              }
                            : null,
                      ),
                      GestureDetector(
                        onTap: () async {
                          final newQty = await _showEditQuantityDialog(context, currentQty);
                          if (newQty != null) {
                            setState(() {
                              _setCartItemQuantity(item, newQty);
                            });
                            setLocalState(() {});
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceVariant,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$currentQty',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.primary),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.add_circle_outline, color: colorScheme.primary),
                        onPressed: () {
                          _addToCart(item);
                          setLocalState(() {});
                        },
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<int?> _showEditQuantityDialog(BuildContext context, int current) async {
    final controller = TextEditingController(text: current.toString());
    return showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تعديل الكمية'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'الكمية',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                final value = int.tryParse(controller.text);
                if (value != null && value >= 0) {
                  Navigator.pop(context, value);
                }
              },
              child: const Text('تأكيد'),
            ),
          ],
        );
      },
    );
  }

  void _showTypeFilterDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.filter_list, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  const Text('تصفية حسب النوع'),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'اختر أنواع المنتجات لعرضها:',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 16),
                    if (_itemTypes.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'لا توجد أنواع منتجات متاحة',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _itemTypes.map((type) {
                          final isSelected = _selectedTypeIds.contains(type.id);
                          return FilterChip(
                            selected: isSelected,
                            onSelected: (selected) {
                              setDialogState(() {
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
                                  color: isSelected ? Colors.white : Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(type.name),
                              ],
                            ),
                            selectedColor: Theme.of(context).colorScheme.primary,
                            checkmarkColor: Colors.white,
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 16),
                    if (_selectedTypeIds.isNotEmpty)
                      Row(
                        children: [
                          TextButton(
                            onPressed: () {
                              setDialogState(() {
                                _selectedTypeIds.clear();
                              });
                            },
                            child: const Text('مسح الكل'),
                          ),
                          const Spacer(),
                          Text(
                            '${_selectedTypeIds.length} نوع محدد',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      // Update the filter state
                    });
                    Navigator.of(context).pop();
                  },
                  child: const Text('تطبيق'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class ItemCard extends StatelessWidget {
  final Item item;
  final int currentQty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final ValueChanged<int> onEdit;
  final ColorScheme colorScheme;

  const ItemCard({
    Key? key,
    required this.item,
    required this.currentQty,
    required this.onAdd,
    required this.onRemove,
    required this.onEdit,
    required this.colorScheme,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
            Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${item.quantity ?? 0}',
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: ItemCounter(
          currentQty: currentQty,
          maxQty: 999, // No limit for buying
          onAdd: onAdd,
          onRemove: onRemove,
          onEdit: onEdit,
          colorScheme: colorScheme,
        ),
      ),
    );
  }
}

class ItemCounter extends StatefulWidget {
  final int currentQty;
  final int maxQty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final ValueChanged<int> onEdit;
  final ColorScheme colorScheme;

  const ItemCounter({
    Key? key,
    required this.currentQty,
    required this.maxQty,
    required this.onAdd,
    required this.onRemove,
    required this.onEdit,
    required this.colorScheme,
  }) : super(key: key);

  @override
  State<ItemCounter> createState() => _ItemCounterState();
}

class _ItemCounterState extends State<ItemCounter> {
  late int qty;

  @override
  void initState() {
    super.initState();
    qty = widget.currentQty;
  }

  @override
  void didUpdateWidget(covariant ItemCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentQty != widget.currentQty) {
      qty = widget.currentQty;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(Icons.remove_circle_outline, color: widget.colorScheme.primary),
          onPressed: qty > 0
              ? () {
                  widget.onRemove();
                  setState(() {
                    qty--;
                  });
                }
              : null,
        ),
        GestureDetector(
          onTap: () async {
            final newQty = await _showEditQuantityDialog(context, qty);
            if (newQty != null) {
              widget.onEdit(newQty);
              setState(() {
                qty = newQty;
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: widget.colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$qty',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: widget.colorScheme.primary),
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.add_circle_outline, color: widget.colorScheme.primary),
          onPressed: () {
            widget.onAdd();
            setState(() {
              qty++;
            });
          },
        ),
      ],
    );
  }

  Future<int?> _showEditQuantityDialog(BuildContext context, int current) async {
    final controller = TextEditingController(text: current.toString());
    return showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تعديل الكمية'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'الكمية',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                final value = int.tryParse(controller.text);
                if (value != null && value >= 0) {
                  Navigator.pop(context, value);
                }
              },
              child: const Text('تأكيد'),
            ),
          ],
        );
      },
    );
  }
} 