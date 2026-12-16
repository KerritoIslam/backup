import 'package:cashier/core/models/item.dart';
import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/core/models/item_type.dart';
import 'package:cashier/core/services/item_types_service.dart';
import 'package:cashier/core/services/purchase_frequency_service.dart';
import 'package:cashier/core/constants/icon_constants.dart';
import 'package:cashier/features/auth/application/bloc/auth_bloc.dart';
import 'package:cashier/features/auth/application/bloc/auth_state.dart';
import 'package:cashier/features/auth/domain/entities/user_entity.dart';
import 'package:cashier/features/clients/domain/entities/client_entity.dart';
import 'package:cashier/services/statedatabase.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:cashier/services/clientdatabase.dart';
import 'package:cashier/services/auth.dart';
import 'package:cashier/services/worker_earnings_service.dart';
import 'package:cashier/core/widgets/item_selection_widget.dart';
import 'package:cashier/core/widgets/type_filter_widget.dart';
import 'package:provider/provider.dart';
import '../../../../main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Outcome extends StatefulWidget {
  const Outcome({super.key});

  @override
  State<Outcome> createState() => _OutcomeState();
}

class _OutcomeState extends State<Outcome> {
  final ValueNotifier<List<Item>> cartNotifier = ValueNotifier([]);
  final ValueNotifier<double> paidAmountNotifier = ValueNotifier(0.0);
  double total = 0;
  double receivedAmount = 0;
  bool loading = false;
  String? selectedClientId;
  String? selectedClientName;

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

  // Controller and focus node for received amount
  final TextEditingController _receivedController = TextEditingController();
  final FocusNode _receivedFocusNode = FocusNode();

  // Add these fields to the _OutcomeState class:
  List<Item> lastSoldCart = [];
  String? lastSoldClientName;
  String? lastSoldUserName;
  double? lastSoldOldDebt;
  double? lastSoldNewDebt;

  // State for expandable client name
  bool showClientName = false;

  // Add at the top of _OutcomeState:
  Map<String, double> _clientCustomPrices = {};
  Map<String, double> _cartEditedPrices = {};

  String? _lastFetchedClientId;

  // Frequency-based ordering
  Map<String, int> _clientFrequencies = {};
  List<Item> _topFrequentItems = [];
  bool _showQuickSelect = true;
  bool _frequenciesLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _extractAndFetchClientData();
  }

  void _extractAndFetchClientData() {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final client = args?['client'];
    String? clientId;
    
    if (client != null) {
      if (client is Map<String, dynamic>) {
        clientId = client['id'] as String?;
      } else if (client is ClientEntity) {
        clientId = client.id;
      } else {
        // Try to access id property dynamically
        try {
          clientId = client.id as String?;
        } catch (e) {
          // Handle error silently
        }
      }
    }
    
    if (clientId != null && clientId.isNotEmpty) {
      if (clientId != _lastFetchedClientId) {
        _fetchClientCustomPrices(clientId);
        _fetchClientFrequencies(clientId);
        _lastFetchedClientId = clientId;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadItemTypes();
    
    // Fetch and print custom prices on initialization if client is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _extractAndFetchClientData();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    _receivedController.dispose();
    _receivedFocusNode.dispose();
    _itemsScrollController.dispose();
    cartNotifier.dispose();
    paidAmountNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    // Get data from route arguments
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final client = args?['client'];
    final user = args?['user'] as AppUser?;
    
    // Robustly extract client name
    if (client != null) {
      if (client is Map && client['title'] != null) {
        selectedClientId = client['id'] as String?;
        selectedClientName = _getClientReceiptName(client);
      } else if (client is dynamic && client.title != null) {
      selectedClientId = client.id as String?;
        selectedClientName = _getClientReceiptName(client);
      }
    } else {
      // Try to get from global provider
      final globalClient = Provider.of<GlobalClient>(context).client;
      if (globalClient != null) {
        selectedClientId = globalClient.id;
        selectedClientName = _getClientReceiptName(globalClient);
      }
    }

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
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.price_change),
                label: const Text('تعديل أسعار العناصر'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => RepriceItemsPage(
                    cartItems: cartNotifier.value.where((item) => (item.soldQuantity ?? 0) > 0).toList(),
                    clientId: selectedClientId,
                    clientCustomPrices: _clientCustomPrices,
                    onPriceSaved: (itemId, newPrice) {
                      setState(() {
                        _clientCustomPrices[itemId] = newPrice;
                        // Update cart item price
                        final cart = List<Item>.from(cartNotifier.value);
                        final idx = cart.indexWhere((i) => i.id == itemId);
                        if (idx != -1) {
                          cart[idx] = cart[idx].copyWith(sellprice: newPrice);
                          cartNotifier.value = cart;
                          _calculateTotal();
                        }
                      });
                    },
                  )),
                ),
              ),
            ),
          ),
          if (selectedClientName != null && selectedClientName!.isNotEmpty)
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              crossFadeState: showClientName ? CrossFadeState.showFirst : CrossFadeState.showSecond,
              firstChild: Container(
                padding: const EdgeInsets.all(16),
                color: colorScheme.primaryContainer,
                child: Row(
                  children: [
                    Icon(Icons.person, color: colorScheme.onPrimaryContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        selectedClientName!,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                          fontSize: 24,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.expand_less, color: colorScheme.onPrimaryContainer),
                      onPressed: () {
                        setState(() {
                          showClientName = false;
                        });
                      },
                      tooltip: 'إخفاء اسم الزبون',
                    ),
                  ],
                ),
              ),
              secondChild: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.expand_more, color: colorScheme.primary),
                  onPressed: () {
                    setState(() {
                      showClientName = true;
                    });
                  },
                  tooltip: 'عرض اسم الزبون',
                ),
              ),
            ),
          if (selectedClientName == null || selectedClientName!.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              color: colorScheme.primaryContainer,
              child: Row(
                children: [
                  Icon(Icons.person, color: colorScheme.onPrimaryContainer),
                  const SizedBox(width: 8),
                  Text(
                    'زبون غير معروف',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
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
                }).toList();

                // Update top frequent items list
                _updateTopFrequentItems(items);

                // Sort: frequency first, then available, then alphabetically
                items.sort((a, b) {
                  final aFreq = _clientFrequencies[a.id] ?? 0;
                  final bFreq = _clientFrequencies[b.id] ?? 0;
                  if (aFreq != bFreq) return bFreq.compareTo(aFreq);
                  final aAvailable = (a.quantity ?? 0) > 0;
                  final bAvailable = (b.quantity ?? 0) > 0;
                  if (aAvailable && !bAvailable) return -1;
                  if (!aAvailable && bAvailable) return 1;
                  return a.title.toLowerCase().compareTo(b.title.toLowerCase());
                });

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

                return Column(
                  children: [
                    // Quick-select bar for most frequent items
                    if (_topFrequentItems.isNotEmpty && _showQuickSelect && !isGridView && searchQuery.isEmpty && _selectedTypeIds.isEmpty)
                      _buildQuickSelectBar(colorScheme),
                    Expanded(
                      child: isGridView
                          ? GridView.builder(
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
                            )
                          : ValueListenableBuilder<List<Item>>(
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
                                    return _buildItemCard(context, item, colorScheme);
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                );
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

  Widget _buildQuickSelectBar(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up, size: 16, color: colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                'الأكثر شراء',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.close, size: 16, color: colorScheme.onSurfaceVariant),
                onPressed: () => setState(() => _showQuickSelect = false),
                tooltip: 'إخفاء',
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _topFrequentItems.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = _topFrequentItems[index];
                final inCart = cartNotifier.value.any((c) => c.id == item.id);
                return Material(
                  color: inCart ? colorScheme.primaryContainer : colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: inCart ? null : () => _addToCart(item),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        border: inCart ? Border.all(color: colorScheme.primary, width: 1.5) : null,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_shopping_cart,
                            size: 16,
                            color: inCart ? colorScheme.primary : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              color: inCart ? colorScheme.primary : colorScheme.onSurface,
                            ),
                          ),
                          if (inCart) ...[
                            const SizedBox(width: 6),
                            Icon(Icons.check, size: 14, color: colorScheme.primary),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, Item item, ColorScheme colorScheme) {
    final isOutOfStock = (item.quantity ?? 0) <= 0;
    final cartItem = cartNotifier.value.firstWhere(
      (c) => c.id == item.id,
      orElse: () => Item(id: item.id, title: item.title),
    );
    final currentQty = cartItem.soldQuantity ?? 0;
    final displayPrice = _clientCustomPrices[item.id] ?? item.sellprice ?? 0.0;
    // Debug print for custom price application
    if (_clientCustomPrices.containsKey(item.id)) {
      print('DEBUG: Item "${item.title}" (ID: ${item.id}) using custom price: ${_clientCustomPrices[item.id]} (original: ${item.sellprice})');
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: (item.imageUrl != null && item.imageUrl!.isNotEmpty && (item.imageUrl!.startsWith('http://') || item.imageUrl!.startsWith('https://')))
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
              '${displayPrice} دج',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 16,
                  color: isOutOfStock ? colorScheme.error : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${item.quantity ?? 0}',
                    style: TextStyle(
                      color: isOutOfStock ? colorScheme.error : colorScheme.onSurfaceVariant,
                      fontWeight: isOutOfStock ? FontWeight.bold : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: isOutOfStock
            ? Icon(Icons.block, color: colorScheme.error)
            : ItemCounter(
                currentQty: currentQty,
                maxQty: item.quantity ?? 0,
                onAdd: () => _addToCart(item),
                onRemove: () => _removeFromCart(item),
                onEdit: (qty) => _setCartItemQuantity(item, qty),
                colorScheme: colorScheme,
              ),
      ),
    );
  }

  Widget _buildCartSection(BuildContext context, ColorScheme colorScheme) {
    return ValueListenableBuilder<double>(
      valueListenable: paidAmountNotifier,
      builder: (context, paidAmount, _) {
        // Ensure the controller text matches the paidAmount
        if (!_receivedFocusNode.hasFocus) {
          final shouldBe = paidAmount == 0 ? '' : paidAmount.toString();
          if (_receivedController.text != shouldBe) {
            _receivedController.text = shouldBe;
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
                          controller: _receivedController,
                          focusNode: _receivedFocusNode,
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            final newAmount = double.tryParse(val) ?? 0;
                            paidAmountNotifier.value = newAmount;
                            receivedAmount = newAmount;
                          },
                          decoration: const InputDecoration(
                            labelText: 'المستلم',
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
                            receivedAmount = 0;
                            _receivedController.text = '';
                          } else {
                            paidAmountNotifier.value = total;
                            receivedAmount = total;
                            _receivedController.text = total.toString();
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
                        width: 80,
                        child: ElevatedButton(
                          onPressed: cartNotifier.value.isEmpty || loading
                              ? null
                              : () async {
                                  _showPaymentDialog();
                                },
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
                              : const Text('بيع'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.print),
                        tooltip: 'طباعة',
                        color: colorScheme.secondary,
                        onPressed: cartNotifier.value.isEmpty || loading
                            ? null
                            : () => _navigateToPrintingPage(paidAmount, useLastSold: false),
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

  int _getCartItemQuantity(String itemId) {
    final cartItem = cartNotifier.value.firstWhere(
      (item) => item.id == itemId,
      orElse: () => Item(id: '', title: ''),
    );
    return cartItem.soldQuantity ?? 0;
  }

  void _addToCart(Item item) {
    if ((item.quantity ?? 0) <= 0) return;
    final cart = List<Item>.from(cartNotifier.value);
    final existingIndex = cart.indexWhere((cartItem) => cartItem.id == item.id);
    final customPrice = _clientCustomPrices[item.id];
    if (existingIndex != -1) {
      final currentQuantity = cart[existingIndex].soldQuantity ?? 0;
      if (currentQuantity < (item.quantity ?? 0)) {
        cart[existingIndex] = cart[existingIndex].copyWith(
          soldQuantity: currentQuantity + 1,
          sellprice: customPrice ?? cart[existingIndex].sellprice ?? item.sellprice,
        );
      }
    } else {
      cart.add(item.copyWith(
        soldQuantity: 1,
        sellprice: customPrice ?? item.sellprice,
      ));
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
          sellprice: cart[existingIndex].sellprice, // Preserve the existing price (could be custom)
        );
      } else {
        cart.removeAt(existingIndex);
      }
    }
    cartNotifier.value = cart;
    _calculateTotal();
  }

  void _calculateTotal() {
    final cart = cartNotifier.value;
    total = cart.fold(0, (sum, item) {
      return sum + ((item.sellprice ?? 0) * (item.soldQuantity ?? 0));
    });
    _updateReceivedAmount();
  }

  void _showPaymentDialog() {
    final colorScheme = Theme.of(context).colorScheme;
    final paymentController = TextEditingController(text: paidAmountNotifier.value.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'إتمام البيع',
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
                  labelText: 'المبلغ المستلم',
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
                receivedAmount = payment;
                Navigator.of(context).pop();
                _completeSale(payment);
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

  Future<void> _completeSale(double payment) async {
    if (cartNotifier.value.isEmpty) return;

    setState(() {
      loading = true;
      receivedAmount = payment;
    });

    try {
      // Update item quantities in Firebase
      for (final item in cartNotifier.value) {
        final newQuantity = (item.quantity ?? 0) - (item.soldQuantity ?? 0);
        final newTotalSold = (item.totalSoldQuantity ?? 0) + (item.soldQuantity ?? 0);
        await DatabaseService().updateItem(
          id: item.id,
          title: item.title,
          buyprice: item.buyprice,
          sellprice: item.sellprice,
          quantity: newQuantity,
          totalSoldQuantity: newTotalSold,
          imageUrl: item.imageUrl,
        );
      }

      // --- DEBT LOGIC REWRITE ---
      // Always fetch previous debt from client (args or global provider)
      double previousDebt = 0.0;
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
      final client = args?['client'];
      if (client != null) {
        if (client is Map<String, dynamic>) {
          previousDebt = (client['Dept'] as num?)?.toDouble() ?? 0.0;
        } else if (client is ClientEntity) {
          previousDebt = client.dept ?? 0.0;
        } else {
          try {
            final debtValue = client.dept;
            previousDebt = (debtValue as num?)?.toDouble() ?? 0.0;
          } catch (e) {
            previousDebt = 0.0;
          }
        }
      } else {
        final globalClient = Provider.of<GlobalClient>(context, listen: false).client;
        if (globalClient != null) {
          previousDebt = globalClient.dept ?? 0.0;
        }
      }

      final remainingAmount = total - payment;
      final newDebt = previousDebt + remainingAmount;
      lastSoldOldDebt = previousDebt;
      lastSoldNewDebt = newDebt;

      // Update client debt in database if there's a remaining amount
      if (remainingAmount > 0 && selectedClientId != null) {
        try {
          await ClientDataBaseService().clientCollection.doc(selectedClientId).update({
            'Dept': newDebt,
          });
        } catch (e) {
          // Don't fail the sale if debt update fails
        }
      }

      // Add to history
      final authState = context.read<AuthBloc>().state;
      AppUser? currentUser;
      if (authState is Authenticated) {
        currentUser = AppUser(
          uid: authState.user.uid,
          name: authState.user.name,
          role: authState.user.role,
          date: authState.user.date != null ? Timestamp.fromDate(authState.user.date!) : null,
          totalIncome: authState.user.totalIncome,
        );
      }
      final userName = currentUser?.name ?? 'مستخدم غير معروف';
      String clientName;
      if (client != null) {
        clientName = _getClientReceiptName(client);
      } else {
        final globalClient = Provider.of<GlobalClient>(context, listen: false).client;
        clientName = _getClientReceiptName(globalClient);
      }
      if (cartNotifier.value.isNotEmpty) {
        try {
          await StatsDatabase().addtohistory(
            userName,
            clientName,
            cartNotifier.value,
            total,
            payment,
            DateTime.now(),
            isSell: true,
            oldDebt: lastSoldOldDebt ?? 0.0,
            newDebt: lastSoldNewDebt ?? 0.0,
          );
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم البيع ولكن فشل في حفظ السجل: $e'),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
      }
      lastSoldCart = List<Item>.from(cartNotifier.value);
      lastSoldClientName = clientName;
      lastSoldUserName = (currentUser != null && currentUser.name != null && currentUser.name!.isNotEmpty)
          ? currentUser.name
          : 'مستخدم';
      
      // Record purchase frequencies for this client
      if (selectedClientId != null && cartNotifier.value.isNotEmpty) {
        try {
          final freqItems = cartNotifier.value
              .where((item) => (item.soldQuantity ?? 0) > 0)
              .map((item) => {
                    'id': item.id,
                    'title': item.title,
                    'quantity': item.soldQuantity ?? 0,
                  })
              .toList();
          await PurchaseFrequencyService.recordSale(selectedClientId!, freqItems);
        } catch (e) {
          print('Error recording purchase frequencies: $e');
        }
      }

      // Track worker earnings if the current user is a worker
      if (currentUser != null && currentUser.role == 'worker' && payment > 0) {
        try {
          await WorkerEarningsService.addEarnings(currentUser.uid, payment);
          print('Added ${payment} to worker ${currentUser.name} earnings');
        } catch (e) {
          print('Error tracking worker earnings: $e');
          // Don't fail the sale if earnings tracking fails
        }
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Text('تمت عملية البيع بنجاح'),
                Spacer(),
                TextButton(
                  onPressed: () {
                    _navigateToPrintingPage(payment, useLastSold: true, oldDebtOverride: lastSoldOldDebt, newDebtOverride: lastSoldNewDebt);
                  },
                  child: const Text('طباعة الفاتورة', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.green,
          ),
        );
      }
      setState(() {
        cartNotifier.value.clear();
        total = 0;
        receivedAmount = 0;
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

  void _navigateToPrintingPage(double payment, {bool useLastSold = false, double? oldDebtOverride, double? newDebtOverride}) {
    final authState = context.read<AuthBloc>().state;
    AppUser? currentUser;
    if (authState is Authenticated) {
      currentUser = AppUser(
        uid: authState.user.uid,
        name: authState.user.name,
        role: authState.user.role,
        date: authState.user.date != null ? Timestamp.fromDate(authState.user.date!) : null,
        totalIncome: authState.user.totalIncome,
      );
    }
    final cartToSend = useLastSold ? lastSoldCart : cartNotifier.value;
    String clientNameToSend;
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final client = args?['client'];
    if (useLastSold) {
      clientNameToSend = lastSoldClientName ?? 'زبون';
    } else if (client != null) {
      clientNameToSend = _getClientReceiptName(client);
    } else {
      final globalClient = Provider.of<GlobalClient>(context, listen: false).client;
      clientNameToSend = _getClientReceiptName(globalClient);
    }
    final userNameToSend = useLastSold
        ? (lastSoldUserName ?? 'مستخدم')
        : ((currentUser != null && currentUser.name != null && currentUser.name!.isNotEmpty) ? currentUser.name : 'مستخدم');

    // Always fetch previous debt for this print
    double previousDebt = 0.0;
    if (useLastSold && lastSoldOldDebt != null) {
      previousDebt = lastSoldOldDebt!;
    } else if (oldDebtOverride != null) {
      previousDebt = oldDebtOverride;
    } else if (client != null) {
      if (client is Map<String, dynamic>) {
        previousDebt = (client['Dept'] as num?)?.toDouble() ?? 0.0;
      } else if (client is ClientEntity) {
        previousDebt = client.dept ?? 0.0;
      } else {
        try {
          final debtValue = client.dept;
          previousDebt = (debtValue as num?)?.toDouble() ?? 0.0;
        } catch (e) {
          previousDebt = 0.0;
        }
      }
    } else {
      final globalClient = Provider.of<GlobalClient>(context, listen: false).client;
      if (globalClient != null) {
        previousDebt = globalClient.dept ?? 0.0;
      }
    }
    final newDebt = (newDebtOverride != null)
        ? newDebtOverride
        : previousDebt + (total - payment);

    Navigator.of(context).pushNamed('/printing', arguments: {
      'cart': cartToSend,
      'total': total,
      'clientName': clientNameToSend,
      'userName': userNameToSend,
      'paid': payment,
      'debt': newDebt, // For PrintingClient
      'oldDebt': previousDebt,
      'newDebt': newDebt,
    });
  }

  String? _getImageUrl(DocumentSnapshot doc) {
    try {
      final data = doc.data() as Map<String, dynamic>?;
      if (data != null && data.containsKey('imageUrl')) {
        final imageUrl = data['imageUrl'] as String?;
        return imageUrl;
      }
    } catch (e) {
      // If there's any error accessing the field, return null
    }
    return null;
  }

  Widget _buildGridItemCard(BuildContext context, Item item, ColorScheme colorScheme) {
    final isOutOfStock = (item.quantity ?? 0) <= 0;
    final displayPrice = _clientCustomPrices[item.id] ?? item.sellprice ?? 0.0;
    // Debug print for custom price application in grid view
    if (_clientCustomPrices.containsKey(item.id)) {
      print('DEBUG GRID: Item "${item.title}" (ID: ${item.id}) using custom price: ${_clientCustomPrices[item.id]} (original: ${item.sellprice})');
    }
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: isOutOfStock ? null : () => _addToCart(item),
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
                '${displayPrice} دج',
                style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 15),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 16, color: isOutOfStock ? colorScheme.error : colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${item.quantity ?? 0}',
                      style: TextStyle(
                        color: isOutOfStock ? colorScheme.error : colorScheme.onSurfaceVariant,
                        fontWeight: isOutOfStock ? FontWeight.bold : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (isOutOfStock)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text('غير متوفر', style: TextStyle(color: colorScheme.error, fontWeight: FontWeight.bold)),
                ),
              if (!isOutOfStock) ...[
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
                          onPressed: (cartItem.soldQuantity ?? 0) > 0
                              ? () {
                                  _removeFromCart(item);
                                  setLocalState(() {});
                                }
                              : null,
                        ),
                        GestureDetector(
                          onTap: () async {
                            final newQty = await _showEditQuantityDialog(context, currentQty, item.quantity ?? 0);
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
                          onPressed: (item.quantity ?? 0) > currentQty
                              ? () {
                                  _addToCart(item);
                                  setLocalState(() {});
                                }
                              : null,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<int?> _showEditQuantityDialog(BuildContext context, int current, int max) async {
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
              helperText: 'الحد الأقصى: $max',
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
                if (value != null && value >= 0 && value <= max) {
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

  void _setCartItemQuantity(Item item, int qty) {
    final cart = List<Item>.from(cartNotifier.value);
    final existingIndex = cart.indexWhere((cartItem) => cartItem.id == item.id);
    if (existingIndex != -1) {
      if (qty > 0) {
        cart[existingIndex] = cart[existingIndex].copyWith(soldQuantity: qty, sellprice: _clientCustomPrices[item.id] ?? item.sellprice);
      } else {
        cart.removeAt(existingIndex);
      }
    } else if (qty > 0) {
      cart.add(item.copyWith(soldQuantity: qty, sellprice: _clientCustomPrices[item.id] ?? item.sellprice));
    }
    cartNotifier.value = cart;
    _calculateTotal();
  }

  // Update received amount when total changes
  void _updateReceivedAmount() {
    if (!_receivedFocusNode.hasFocus && paidAmountNotifier.value == 0 && total > 0) {
      paidAmountNotifier.value = total;
      receivedAmount = total;
      _receivedController.text = total.toString();
    }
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

  String _getClientReceiptName(dynamic client) {
    if (client == null) return 'زبون';
    // If client is a Map (from route arguments)
    if (client is Map<String, dynamic>) {
      // Check for editedItems first
      final editedItems = client['editedItems'] as List<dynamic>?;
      if (editedItems != null && editedItems.isNotEmpty) {
        for (final item in editedItems) {
          if (item is Map<String, dynamic> && item['receiptName'] != null) {
            return item['receiptName'] as String;
          }
        }
      }
      // Fallback to title
      return client['title'] as String? ?? 'زبون';
    }
    // If client is a ClientEntity
    if (client is ClientEntity) {
      // Check for editedItems first
      if (client.editedItems != null && client.editedItems!.isNotEmpty) {
        for (final item in client.editedItems!) {
          if (item['receiptName'] != null) {
            return item['receiptName'] as String;
          }
        }
      }
      // Fallback to title
      return client.title;
    }
    // If client has editedItems property
    try {
      final editedItems = client.editedItems as List<dynamic>?;
      if (editedItems != null && editedItems.isNotEmpty) {
        for (final item in editedItems) {
          if (item is Map<String, dynamic> && item['receiptName'] != null) {
            return item['receiptName'] as String;
          }
        }
      }
    } catch (e) {
      // Ignore errors and fallback to title
    }
    // Final fallback to title
    try {
      return client.title as String? ?? 'زبون';
    } catch (e) {
      return 'زبون';
    }
  }

  Future<void> _fetchClientFrequencies(String? clientId) async {
    if (clientId == null || clientId.isEmpty) {
      setState(() {
        _clientFrequencies = {};
        _topFrequentItems = [];
        _frequenciesLoaded = false;
      });
      return;
    }
    final freqs = await PurchaseFrequencyService.getClientFrequencies(clientId);
    setState(() {
      _clientFrequencies = freqs;
      _frequenciesLoaded = true;
    });
  }

  void _updateTopFrequentItems(List<Item> allItems) {
    final sorted = List<Item>.from(allItems)
      ..sort((a, b) {
        final aFreq = _clientFrequencies[a.id] ?? 0;
        final bFreq = _clientFrequencies[b.id] ?? 0;
        return bFreq.compareTo(aFreq);
      });
    _topFrequentItems = sorted.take(8).where((i) => (i.quantity ?? 0) > 0).toList();
  }

  Future<void> _fetchClientCustomPrices(String? clientId) async {
    if (clientId == null) return;
    
    try {
      final snapshot = await FirebaseFirestore.instance.collection('clients').doc(clientId).collection('customPrices').get();
      
      final customPrices = {
        for (var doc in snapshot.docs)
          (doc.data()['itemId'] as String): (doc.data()['customPrice'] as num?)?.toDouble() ?? 0.0,
      };
      
      setState(() {
        _clientCustomPrices = customPrices;
      });
    } catch (e) {
      setState(() {
        _clientCustomPrices = {};
      });
    }
  }
}

class ItemCard extends StatelessWidget {
  final Item item;
  final int currentQty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final ValueChanged<int> onEdit;
  final bool isOutOfStock;
  final ColorScheme colorScheme;

  const ItemCard({
    Key? key,
    required this.item,
    required this.currentQty,
    required this.onAdd,
    required this.onRemove,
    required this.onEdit,
    required this.isOutOfStock,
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
              '${item.sellprice ?? 0} دج',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 16,
                  color: isOutOfStock ? colorScheme.error : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${item.quantity ?? 0}',
                    style: TextStyle(
                      color: isOutOfStock ? colorScheme.error : colorScheme.onSurfaceVariant,
                      fontWeight: isOutOfStock ? FontWeight.bold : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: isOutOfStock
            ? Icon(Icons.block, color: colorScheme.error)
            : ItemCounter(
                currentQty: currentQty,
                maxQty: item.quantity ?? 0,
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
            final newQty = await _showEditQuantityDialog(context, qty, widget.maxQty);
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
          onPressed: widget.maxQty > qty
              ? () {
                  widget.onAdd();
                  setState(() {
                    qty++;
                  });
                }
              : null,
        ),
      ],
    );
  }

  Future<int?> _showEditQuantityDialog(BuildContext context, int current, int max) async {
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
              helperText: 'الحد الأقصى: $max',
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
                if (value != null && value >= 0 && value <= max) {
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

class RepriceItemsPage extends StatefulWidget {
  final List<Item> cartItems;
  final String? clientId;
  final Map<String, double> clientCustomPrices;
  final void Function(String itemId, double newPrice) onPriceSaved;
  const RepriceItemsPage({Key? key, required this.cartItems, required this.clientId, required this.clientCustomPrices, required this.onPriceSaved}) : super(key: key);
  @override
  State<RepriceItemsPage> createState() => _RepriceItemsPageState();
}

class _RepriceItemsPageState extends State<RepriceItemsPage> {
  final Map<String, TextEditingController> _controllers = {};
  @override
  void initState() {
    super.initState();
    for (final item in widget.cartItems) {
      final price = widget.clientCustomPrices[item.id] ?? item.sellprice ?? 0.0;
      _controllers[item.id] = TextEditingController(text: price.toStringAsFixed(2));
    }
  }
  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تعديل أسعار العناصر')), 
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: widget.cartItems.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, index) {
          final item = widget.cartItems[index];
          final controller = _controllers[item.id]!;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(
                    item.imageUrl!,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported_outlined, size: 20, color: Colors.grey),
                  ),
                )
              else
                const Icon(Icons.inventory_2_outlined, size: 40, color: Colors.grey),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('x${item.soldQuantity ?? 0}', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              SizedBox(
                width: 80,
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'السعر'),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.save, color: Colors.blue),
                tooltip: 'حفظ السعر لهذا العميل',
                onPressed: () async {
                  final newPrice = double.tryParse(controller.text);
                  if (newPrice != null && widget.clientId != null) {
                    await FirebaseFirestore.instance.collection('clients').doc(widget.clientId).collection('customPrices').doc(item.id).set({
                      'itemId': item.id,
                      'customPrice': newPrice,
                      'lastUpdated': FieldValue.serverTimestamp(),
                    });
                    widget.onPriceSaved(item.id, newPrice);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ السعر')));
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
} 