import 'dart:io';

import 'package:cashier/base/pages/loading.dart';
import 'package:cashier/base/pages/models.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Stock2 extends StatefulWidget {
  const Stock2({super.key});

  @override
  State<Stock2> createState() => _Stock2State();
}

class _Stock2State extends State<Stock2> {
  final bool _selected = false;
  File? file;
  final TextEditingController _searchController = TextEditingController();
  List<Item> _filteredItems = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query, List<Item> items) {
    setState(() {
      _filteredItems = items.where((item) {
        final title = item.title.toLowerCase();
        final searchQuery = query.toLowerCase();
        return title.contains(searchQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    AppUser user = ((ModalRoute.of(context)!.settings.arguments)
        as Map<String, dynamic>)['user'];
    final items = Provider.of<QuerySnapshot?>(context);

    List<Item> listofitems = items == null
        ? []
        : items.docs.map((doc) {
            return Item(
                title: doc['Title'],
                id: doc.id,
                lable: doc['lable'],
                buyprice: doc['BuyPrice'],
                sellprice: doc['SellPrice'],
                quantity: doc['Quantity'],
                totalSoldQuantity: doc['TotalSoldQuantity']);
          }).toList();
    listofitems.sort((a, b) => a.title.compareTo(b.title));

    if (_filteredItems.isEmpty && _searchController.text.isEmpty) {
      _filteredItems = listofitems;
    }

    void ChecknegativeQTE() {
      for (Item item in listofitems) {
        if ((item.quantity ?? 0) < 0) {
          showDialog(
              context: context,
              builder: (BuildContext context) => AlertDialog(
                    title: const Text('تحذير'),
                    content: const Text('لا يمكن أن تكون الكمية سالبة'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('حسناً'),
                      ),
                    ],
                  ));
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => Loading(user: user)),
              (Route<dynamic> route) => false,
            );
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'بحث',
            border: InputBorder.none,
            hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          style: TextStyle(color: colorScheme.onSurface),
          onChanged: (value) => _filterItems(value, listofitems),
        ),
        actions: [
          IconButton(
            onPressed: () {
              for (Item item in listofitems) {
                DatabaseService().updateItem(
                  id: item.id,
                  title: item.title,
                  buyprice: item.buyprice,
                  sellprice: item.sellprice,
                  lable: item.lable,
                  quantity: 0,
                  totalSoldQuantity: item.totalSoldQuantity,
                );
              }
            },
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'إعادة تعيين المخزون',
          ),
          IconButton(
            onPressed: () {
              showDialog(
                  context: context,
                  builder: (context) =>
                      StatefulBuilder(builder: (context, setState) {
                        return AlertDialog(
                          icon: const Icon(Icons.warning_rounded),
                          title: const Text('هل أنت متأكد؟'),
                          content: const Text('سيتم حذف جميع المنتجات'),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: const Text('لا'),
                            ),
                            FilledButton(
                              onPressed: () {
                                setState(() {
                                  for (Item item in listofitems) {
                                    DatabaseService().deleteItem(item.id);
                                  }
                                });
                                Navigator.of(context).pop();
                              },
                              child: const Text('نعم'),
                            ),
                          ],
                        );
                      }));
            },
            icon: const Icon(Icons.delete_rounded),
            tooltip: 'حذف جميع المنتجات',
          ),
          TextButton(
              onPressed: () {
                for (Item item in listofitems) {
                  DatabaseService().updateItem(
                    id: item.id,
                    title: item.title,
                    buyprice: item.buyprice,
                    sellprice: item.sellprice,
                    lable: item.lable,
                    quantity: 1000,
                    totalSoldQuantity: item.totalSoldQuantity,
                  );
                }
              },
              child: Text(
                '1000',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              )),
        ],
      ),
      body: listofitems.isEmpty
          ? Center(
              child: CircularProgressIndicator(
                color: colorScheme.primary,
              ),
            )
          : SafeArea(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filteredItems.length,
                itemBuilder: (context, index) {
                  final item = _filteredItems[index];
                  final isLowStock = (item.quantity ?? 0) < 10;
                  final isOutOfStock = (item.quantity ?? 0) <= 0;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: item.lable?.isNotEmpty ?? false
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.lable!,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color:
                                          colorScheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.image_not_supported_rounded,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  );
                                },
                              ),
                            )
                          : Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.inventory_2_rounded,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              item.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${item.sellprice} DA',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                item.quantity! > 0
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.error_outline_rounded,
                                size: 16,
                                color: item.quantity! > 0
                                    ? Colors.green
                                    : colorScheme.error,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'المخزون: ${item.quantity}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: item.quantity! > 0
                                            ? Colors.green
                                            : colorScheme.error,
                                      ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isOutOfStock
                                  ? colorScheme.error
                                  : isLowStock
                                      ? colorScheme.tertiary
                                      : colorScheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${item.quantity}',
                              style: TextStyle(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          IconButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return StatefulBuilder(
                                      builder: (context, setState) {
                                    String newtitle = item.title;
                                    int newQuantity = item.quantity ?? 0;
                                    double newBuyPrice = item.buyprice ?? 0;
                                    double newSellPrice = item.sellprice ?? 0;
                                    return AlertDialog(
                                      title: const Text('تعديل المنتج'),
                                      content: SingleChildScrollView(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            TextField(
                                              controller:
                                                  TextEditingController()
                                                    ..text = item.title,
                                              decoration: const InputDecoration(
                                                labelText: 'اسم المنتج',
                                                border: OutlineInputBorder(),
                                              ),
                                              onChanged: (value) {
                                                newtitle = value;
                                              },
                                            ),
                                            const SizedBox(height: 16),
                                            TextField(
                                              onChanged: (value) {
                                                newQuantity =
                                                    int.tryParse(value) ?? 0;
                                              },
                                              keyboardType:
                                                  TextInputType.number,
                                              decoration: InputDecoration(
                                                labelText: 'الكمية الجديدة',
                                                hintText:
                                                    'الكمية الحالية: ${item.quantity}',
                                                border:
                                                    const OutlineInputBorder(),
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            TextField(
                                              onChanged: (value) {
                                                newBuyPrice =
                                                    double.tryParse(value) ?? 0;
                                              },
                                              keyboardType:
                                                  TextInputType.number,
                                              decoration: InputDecoration(
                                                labelText: 'سعر الشراء',
                                                hintText:
                                                    'السعر الحالي: ${item.buyprice}',
                                                border:
                                                    const OutlineInputBorder(),
                                                suffixText: 'DA',
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            TextField(
                                              onChanged: (value) {
                                                newSellPrice =
                                                    double.tryParse(value) ?? 0;
                                              },
                                              keyboardType:
                                                  TextInputType.number,
                                              decoration: InputDecoration(
                                                labelText: 'سعر البيع',
                                                hintText:
                                                    'السعر الحالي: ${item.sellprice}',
                                                border:
                                                    const OutlineInputBorder(),
                                                suffixText: 'DA',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                          child: const Text('إلغاء'),
                                        ),
                                        FilledButton(
                                          onPressed: () {
                                            DatabaseService().updateItem(
                                              id: item.id,
                                              title: newtitle,
                                              buyprice: newBuyPrice,
                                              sellprice: newSellPrice,
                                              lable: item.lable,
                                              quantity: newQuantity,
                                              totalSoldQuantity:
                                                  item.totalSoldQuantity,
                                            );
                                            Navigator.of(context).pop();
                                          },
                                          child: const Text('حفظ'),
                                        ),
                                      ],
                                    );
                                  });
                                },
                              );
                            },
                            icon: const Icon(Icons.edit_rounded),
                            tooltip: 'تعديل المنتج',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
