import 'package:cashier/base/pages/loading.dart';
import 'package:cashier/base/pages/outcome/clients.dart';
import 'package:cashier/services/auth.dart';
import 'package:cashier/services/clientdatabase.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:cashier/services/statedatabase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models.dart';

class Outcome extends StatefulWidget {
  const Outcome({super.key});

  @override
  State<Outcome> createState() => _OutcomeState();
}

double got = 0;
bool correctQuantity = true;

List<Item> outcome = [];
double total() {
  double price = 0;
  for (int i = 0; i < outcome.length; i++) {
    price += (outcome[i].sellprice ?? 0) * (outcome[i].soldQuantity ?? 0);
  }
  return price;
}

Color checkQuantityColor(int quantity, int soldQuantity) {
  correctQuantity = quantity >= soldQuantity;
  return correctQuantity ? Colors.green : Colors.red;
}

class _OutcomeState extends State<Outcome> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    outcome.sort((a, b) => a.title.compareTo(b.title));

    // Fix the type error by properly handling the QuerySnapshot
    final args =
        (ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>);
    final List<Item> items = args['items'] as List<Item>;
    final Client client = args['client'] as Client;
    final AppUser user = args['user'] as AppUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('بيع'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed('/print', arguments: {
                'outcome': outcome,
                'total': total(),
                'client': client,
                'got': got,
                'user': user.name,
              });
            },
            icon: const Icon(Icons.print_rounded),
          ),
          IconButton(
            onPressed: () async {
              for (int i = 0; i < outcome.length; i++) {
                DatabaseService().updateItem(
                  id: outcome[i].id,
                  title: outcome[i].title,
                  buyprice: outcome[i].buyprice ?? 0,
                  sellprice: outcome[i].sellprice ?? 0,
                  lable: outcome[i].lable ?? '',
                  quantity: (outcome[i].quantity ?? 0) -
                      (outcome[i].soldQuantity ?? 0),
                  totalSoldQuantity: (outcome[i].totalSoldQuantity ?? 0) +
                      (outcome[i].soldQuantity ?? 0),
                );
              }

              await StatsDatabase().addtohistory(
                user.name ?? 'unnamed',
                client.title,
                outcome,
                total(),
                got,
                DateTime.now(),
              );

              if (user.role == 'worker') {
                AuthService().updateUserData(
                  uid: user.uid,
                  role: 'worker',
                  name: user.name ?? 'unnamed',
                  date: user.date ?? Timestamp.now(),
                  totalincome: (user.totalIncome ?? 0) + total(),
                );
              }
              ClientDataBaseService().updateClient(
                id: client.id,
                title: client.title,
                dept: client.dept ?? 0 + total() - got,
                phone: client.phone,
              );

              outcome.clear();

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
          if (outcome.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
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
                      'اضغط على زر الإضافة لبدء البيع',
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
                itemCount: outcome.length,
                itemBuilder: (context, index) {
                  final item = outcome[index];
                  final quantity = item.quantity ?? 0;
                  final soldQuantity = item.soldQuantity ?? 0;
                  final isQuantityValid = quantity >= soldQuantity;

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
                                      Row(
                                        children: [
                                          Text(
                                            'الكمية: ${item.soldQuantity}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            isQuantityValid
                                                ? Icons
                                                    .check_circle_outline_rounded
                                                : Icons.error_outline_rounded,
                                            size: 16,
                                            color: isQuantityValid
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                          Text(
                                            'المخزون: $quantity',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: isQuantityValid
                                                      ? Colors.green
                                                      : Colors.red,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${((item.sellprice ?? 0) * (item.soldQuantity ?? 0)).toString()} DA',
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
                                      '${item.sellprice} DA للوحدة',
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
                                                          outcome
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
                                                    outcome[index] = soldItem;
                                                    outcome[index]
                                                            .soldQuantity =
                                                        soldQuantity ??
                                                            outcome[index]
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
                          final result = await Navigator.pushNamed(
                            context,
                            '/picking',
                            arguments: {'items': items, 'parent': 'selling'},
                          );

                          if (result != null && result is Item) {
                            setState(() {
                              outcome.add(result);
                            });
                          }
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('إضافة منتج'),
                      ),
                    ],
                  ),
                  if (outcome.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration(
                              labelText: 'المبلغ المستلم',
                              border: OutlineInputBorder(),
                              suffixText: 'DA',
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              setState(() {
                                got = double.tryParse(value) ?? 0;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'المتبقي: ${(total() - got).toStringAsFixed(2)} DA',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: (total() - got) <= 0
                                        ? Colors.green
                                        : colorScheme.error,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
