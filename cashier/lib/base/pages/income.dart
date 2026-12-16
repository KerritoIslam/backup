import 'package:cashier/base/pages/loading.dart';
import 'package:cashier/services/auth.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:cashier/services/statedatabase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'models.dart';

class Income extends StatefulWidget {
  const Income({super.key});

  @override
  State<Income> createState() => _IncomeState();
}

List<Item> income = [];
double total() {
  double price = 0;
  for (int i = 0; i < income.length; i++) {
    price += (income[i].buyprice ?? 0) * (income[i].soldQuantity ?? 0);
  }
  return price;
}

class _IncomeState extends State<Income> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    income.sort((a, b) => a.title.compareTo(b.title));

    // Fix the type error by properly handling the QuerySnapshot
    final args =
        (ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>);
    final QuerySnapshot? documents = args['items'];
    final List<Item> items = documents?.docs.map((doc) {
          return Item(
            title: doc['Title'],
            id: doc.id,
            lable: doc['lable'],
            buyprice: doc['BuyPrice'],
            sellprice: doc['SellPrice'],
            quantity: doc['Quantity'],
            totalSoldQuantity: doc['TotalSoldQuantity'],
          );
        }).toList() ??
        [];

    AppUser user = args['user'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('شراء'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              for (int i = 0; i < income.length; i++) {
                DatabaseService().updateItem(
                  id: income[i].id,
                  title: income[i].title,
                  buyprice: income[i].buyprice ?? 0,
                  sellprice: income[i].sellprice ?? 0,
                  lable: income[i].lable ?? '',
                  quantity:
                      (income[i].quantity ?? 0) + (income[i].soldQuantity ?? 0),
                  totalSoldQuantity: income[i].totalSoldQuantity ?? 0,
                );
              }

              await StatsDatabase().addtohistory(
                user.name ?? 'unnamed',
                'شراء',
                income,
                total(),
                0,
                DateTime.now(),
              );

              if (user.role == 'worker') {
                AuthService().updateUserData(
                  uid: user.uid,
                  role: 'worker',
                  name: user.name ?? 'unnamed',
                  date: user.date ?? Timestamp.now(),
                  totalincome: (user.totalIncome ?? 0) - total(),
                );
              }

              income.clear();

              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                    builder: (context) => Loading(
                          user: user,
                        )),
                (Route<dynamic> route) => false,
              );
            },
            icon: const Icon(Icons.save_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (income.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 64,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'لا توجد عناصر في السلة',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'اضغط على زر الإضافة لبدء الشراء',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: income.length,
                itemBuilder: (context, index) {
                  final item = income[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          item.soldQuantity = (item.soldQuantity ?? 0) + 1;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'الكمية: ${item.soldQuantity}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${((item.buyprice ?? 0) * (item.soldQuantity ?? 0)).toString()} DA',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: colorScheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${item.buyprice} DA للوحدة',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          int? soldQuantity;
                                          Item soldItem = item;
                                          return AlertDialog(
                                            title: const Text('تعديل'),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: TextField(
                                                        decoration:
                                                            const InputDecoration(
                                                          labelText: 'الكمية',
                                                          border:
                                                              OutlineInputBorder(),
                                                        ),
                                                        onChanged: (value) {
                                                          soldQuantity =
                                                              int.parse(value);
                                                        },
                                                        keyboardType:
                                                            TextInputType
                                                                .number,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 16),
                                                    IconButton(
                                                      onPressed: () {
                                                        setState(() {
                                                          income
                                                              .removeAt(index);
                                                        });
                                                        Navigator.of(context)
                                                            .pop();
                                                      },
                                                      icon: const Icon(Icons
                                                          .delete_outline_rounded),
                                                      color: colorScheme.error,
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 16),
                                                DropdownButtonFormField<Item>(
                                                  decoration:
                                                      const InputDecoration(
                                                    labelText: 'المنتج',
                                                    border:
                                                        OutlineInputBorder(),
                                                  ),
                                                  value: soldItem,
                                                  items: items.map((Item item) {
                                                    return DropdownMenuItem(
                                                      value: item,
                                                      child: Text(item.title),
                                                    );
                                                  }).toList(),
                                                  onChanged: (Item? item) {
                                                    if (item != null) {
                                                      setState(() {
                                                        soldItem = item;
                                                      });
                                                    }
                                                  },
                                                ),
                                              ],
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context).pop();
                                                },
                                                child: const Text('الغاء'),
                                              ),
                                              FilledButton(
                                                onPressed: () {
                                                  setState(() {
                                                    income[index] = soldItem;
                                                    income[index].soldQuantity =
                                                        soldQuantity ??
                                                            income[index]
                                                                .soldQuantity ??
                                                            0;
                                                  });
                                                  Navigator.of(context).pop();
                                                },
                                                child: const Text('تأكيد'),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    });
                                  },
                                  icon: const Icon(Icons.edit_rounded),
                                  label: const Text('تعديل'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'المجموع',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            Text(
                              '${total()} DA',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () async {
                          Item? boughtItem =
                              await Navigator.of(context).pushNamed(
                            '/picking',
                            arguments: {'items': items, 'parent': 'buying'},
                          ) as Item?;
                          if (boughtItem != null) {
                            setState(() {
                              income.add(boughtItem);
                            });
                          }
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('إضافة منتج'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
