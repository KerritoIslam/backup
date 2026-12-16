import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cashier/core/models/item.dart';
import 'package:cashier/core/widgets/item_selection_widget.dart';

class ClientManagementPage extends StatefulWidget {
  const ClientManagementPage({Key? key}) : super(key: key);

  @override
  State<ClientManagementPage> createState() => _ClientManagementPageState();
}

class _ClientManagementPageState extends State<ClientManagementPage> {
  String _searchQuery = '';
  TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة العملاء'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'بحث عن عميل...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('clients').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('خطأ: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data?.docs ?? [];
                final filtered = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = data['Title']?.toString() ?? '';
                  return _searchQuery.isEmpty || name.contains(_searchQuery);
                }).toList();
                if (filtered.isEmpty) {
                  return const Center(child: Text('لا يوجد عملاء'));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final doc = filtered[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final name = data['Title']?.toString() ?? '';
                    final phone = data['Phone']?.toString() ?? '';
                    final debt = (data['Dept'] as num?)?.toDouble() ?? 0.0;
                    return ExpansionTile(
                      leading: const Icon(Icons.person),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('الهاتف: $phone'),
                      children: [
                        Divider(),
                        _buildDebtLogSection(doc.id, debt, context),
                        Divider(),
                        ListTile(
                          title: const Text('إدارة الديون', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('سجل الديون اليومي، دفع الديون، إلخ...'),
                          trailing: Chip(label: Text('الرصيد: ${debt.toStringAsFixed(2)} دج'), backgroundColor: debt > 0 ? Colors.red[100] : Colors.green[100]),
                        ),
                        ListTile(
                          title: const Text('سجل العمليات', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('عرض جميع العمليات السابقة مع هذا العميل'),
                        ),
                        _buildCustomPricesSection(doc.id, context),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomPricesSection(String clientId, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('الأسعار المخصصة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: 'إضافة سعر مخصص',
                    onPressed: () => _showAddCustomPriceDialog(clientId, context),
                  ),
                ],
              ),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('clients').doc(clientId).collection('customPrices').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text('خطأ: {snapshot.error}');
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Text('لا توجد أسعار مخصصة بعد.');
                  }
                  // Cache for item prices
                  final Map<String, Item> itemCache = {};
                  return FutureBuilder<QuerySnapshot>(
                    future: FirebaseFirestore.instance.collection('item').get(),
                    builder: (context, itemSnapshot) {
                      if (itemSnapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (itemSnapshot.hasError) {
                        return Text('خطأ في تحميل المنتجات: {itemSnapshot.error}');
                      }
                      final itemDocs = itemSnapshot.data?.docs ?? [];
                      for (var doc in itemDocs) {
                        final data = doc.data() as Map<String, dynamic>;
                        itemCache[doc.id] = Item(
                          id: doc.id,
                          title: data['Title'] as String? ?? '',
                          buyprice: (data['BuyPrice'] as num?)?.toDouble(),
                          sellprice: (data['SellPrice'] as num?)?.toDouble(),
                          quantity: data['Quantity'] as int?,
                          totalSoldQuantity: data['TotalSoldQuantity'] as int?,
                          imageUrl: data['imageUrl'] as String?,
                          typeIds: (data['typeIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
                        );
                      }
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: docs.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final data = docs[index].data() as Map<String, dynamic>;
                          final itemId = data['itemId'] as String? ?? '';
                          final customPrice = (data['customPrice'] as num?)?.toDouble() ?? 0.0;
                          final item = itemCache[itemId];
                          final itemName = item?.title ?? 'منتج ($itemId)';
                          final itemImage = item?.imageUrl;
                          final defaultPrice = item?.sellprice;
                          final isCustom = defaultPrice != null && customPrice != defaultPrice;
                          final controller = TextEditingController(text: customPrice.toStringAsFixed(2));
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (itemImage != null && itemImage.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 4),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Image.network(
                                        itemImage,
                                        width: 32,
                                        height: 32,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported_outlined, size: 20, color: Colors.grey),
                                      ),
                                    ),
                                  ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              itemName,
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                              style: const TextStyle(fontWeight: FontWeight.w500),
                                            ),
                                          ),
                                          if (isCustom)
                                            Padding(
                                              padding: const EdgeInsets.only(right: 8),
                                              child: Chip(
                                                label: const Text('معدل', style: TextStyle(color: Colors.white)),
                                                backgroundColor: Colors.blue[400],
                                                visualDensity: VisualDensity.compact,
                                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (isCustom && defaultPrice != null)
                                        Text(
                                          'السعر الأصلي: ${defaultPrice.toStringAsFixed(2)} دج',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                            decoration: TextDecoration.lineThrough,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          maxLines: 1,
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 80,
                                  child: TextField(
                                    controller: controller,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'السعر',
                                      isDense: true,
                                      border: OutlineInputBorder(),
                                    ),
                                    style: const TextStyle(
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onSubmitted: (val) async {
                                      final newPrice = double.tryParse(val);
                                      if (newPrice != null && newPrice != customPrice) {
                                        await FirebaseFirestore.instance.collection('clients').doc(clientId).collection('customPrices').doc(itemId).update({
                                          'customPrice': newPrice,
                                          'lastUpdated': FieldValue.serverTimestamp(),
                                        });
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث السعر')));
                                      }
                                    },
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  tooltip: 'حذف السعر',
                                  onPressed: () async {
                                    await FirebaseFirestore.instance.collection('clients').doc(clientId).collection('customPrices').doc(itemId).delete();
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف السعر')));
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
              ElevatedButton(
                onPressed: () => _showSetPricesAsDefaultDialog(clientId, context),
                child: const Text('تعيين هذه الأسعار كأسعار افتراضية'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDebtLogSection(String clientId, double currentDebt, BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('سجل الديون', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('إضافة دفعة'),
                    style: ElevatedButton.styleFrom(minimumSize: const Size(0, 36), padding: const EdgeInsets.symmetric(horizontal: 12)),
                    onPressed: () => _showAddPaymentDialog(clientId, context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('clients').doc(clientId).collection('debtLog').orderBy('timestamp', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text('خطأ: ${snapshot.error}');
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Text('لا توجد عمليات دين بعد.');
                  }
                  // Calculate running balance (from currentDebt backwards)
                  double runningBalance = currentDebt;
                  final List<Widget> entries = [];
                  for (final doc in docs) {
                    final data = doc.data() as Map<String, dynamic>;
                    final type = data['type'] as String? ?? 'unknown';
                    final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
                    final note = data['note'] as String?;
                    final timestamp = (data['timestamp'] as Timestamp?)?.toDate();
                    final userName = data['userName'] as String?;
                    // For display: purchases increase debt, payments/adjustments decrease
                    Color entryColor;
                    IconData entryIcon;
                    String typeLabel;
                    if (type == 'purchase') {
                      entryColor = Colors.red[400]!;
                      entryIcon = Icons.shopping_cart;
                      typeLabel = 'شراء';
                    } else if (type == 'payment') {
                      entryColor = Colors.green[600]!;
                      entryIcon = Icons.payments;
                      typeLabel = 'دفعة';
                    } else {
                      entryColor = Colors.blue[400]!;
                      entryIcon = Icons.edit;
                      typeLabel = 'تعديل';
                    }
                    // Show sign for amount
                    final showAmount = type == 'purchase' ? '+${amount.toStringAsFixed(2)}' : '-${amount.abs().toStringAsFixed(2)}';
                    // Add entry
                    entries.add(
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: entryColor.withOpacity(0.15),
                          child: Icon(entryIcon, color: entryColor),
                        ),
                        title: Row(
                          children: [
                            Text(typeLabel, style: TextStyle(color: entryColor, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            Text(showAmount, style: TextStyle(color: entryColor, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (note != null && note.isNotEmpty)
                              Text(note, style: const TextStyle(fontSize: 12)),
                            if (userName != null)
                              Text('بواسطة: $userName', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            if (timestamp != null)
                              Text('${timestamp.toLocal()}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('الرصيد', style: TextStyle(fontSize: 11, color: colorScheme.primary)),
                            Text(runningBalance.toStringAsFixed(2), style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary)),
                          ],
                        ),
                      ),
                    );
                    // Update running balance for next entry
                    if (type == 'purchase') {
                      runningBalance -= amount;
                    } else {
                      runningBalance += amount.abs();
                    }
                  }
                  return Column(children: entries);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddCustomPriceDialog(String clientId, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        Item? selectedItem;
        final priceController = TextEditingController();
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('إضافة سعر مخصص'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () async {
                      final item = await showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (context) => SizedBox(
                          height: MediaQuery.of(context).size.height * 0.7,
                          child: SingleItemPicker(),
                        ),
                      ) as Item?;
                      if (item != null) {
                        setState(() {
                          selectedItem = item;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          if (selectedItem?.imageUrl != null && selectedItem!.imageUrl!.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.network(
                                selectedItem!.imageUrl!,
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported_outlined, size: 20, color: Colors.grey),
                              ),
                            )
                          else
                            const Icon(Icons.inventory_2_outlined, size: 36, color: Colors.grey),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              selectedItem?.title ?? 'اختر المنتج...',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: selectedItem == null ? Colors.grey : Colors.black,
                              ),
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'السعر المخصص'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (selectedItem == null) return;
                    final itemId = selectedItem!.id;
                    final price = double.tryParse(priceController.text.trim());
                    if (itemId.isNotEmpty && price != null) {
                      try {
                        await FirebaseFirestore.instance.collection('clients').doc(clientId).collection('customPrices').doc(itemId).set({
                          'itemId': itemId,
                          'customPrice': price,
                          'lastUpdated': FieldValue.serverTimestamp(),
                        });
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت إضافة السعر المخصص')));
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في حفظ السعر: $e')));
                      }
                    }
                  },
                  child: const Text('إضافة'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddPaymentDialog(String clientId, BuildContext context) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    final colorScheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة دفعة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'المبلغ'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text.trim());
                if (amount == null || amount <= 0) return;
                final note = noteController.text.trim();
                // Get user info if available (optional, can be improved)
                final userName = 'مدير';
                final now = DateTime.now();
                // Add payment entry
                await FirebaseFirestore.instance.collection('clients').doc(clientId).collection('debtLog').add({
                  'type': 'payment',
                  'amount': -amount, // Store as negative for payment
                  'timestamp': now,
                  'note': note,
                  'userName': userName,
                });
                // Update main debt field
                final clientRef = FirebaseFirestore.instance.collection('clients').doc(clientId);
                await FirebaseFirestore.instance.runTransaction((transaction) async {
                  final snapshot = await transaction.get(clientRef);
                  final data = snapshot.data() as Map<String, dynamic>?;
                  final currentDebt = (data?['Dept'] as num?)?.toDouble() ?? 0.0;
                  final newDebt = currentDebt - amount;
                  transaction.update(clientRef, {'Dept': newDebt});
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت إضافة الدفعة')));
              },
              child: const Text('تأكيد'),
            ),
          ],
        );
      },
    );
  }

  void _showSetPricesAsDefaultDialog(String clientId, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد تعيين الأسعار كأسعار افتراضية'),
          content: const Text('هل أنت متأكد أنك تريد تعيين هذه الأسعار كأسعار افتراضية؟ سيتم تحديث جميع الأسعار الأصلية في المنتجات بالسعر المخصص لهذا العميل.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context); // Close dialog immediately
                final customPricesSnapshot = await FirebaseFirestore.instance
                    .collection('clients')
                    .doc(clientId)
                    .collection('customPrices')
                    .get();
                for (var doc in customPricesSnapshot.docs) {
                  final data = doc.data();
                  final itemId = data['itemId'] as String? ?? '';
                  final customPrice = (data['customPrice'] as num?)?.toDouble() ?? 0.0;
                  if (itemId.isNotEmpty) {
                    await FirebaseFirestore.instance.collection('item').doc(itemId).update({'SellPrice': customPrice});
                  }
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تعيين الأسعار كأسعار افتراضية')),
                  );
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