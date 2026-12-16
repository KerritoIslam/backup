import 'package:cashier/base/pages/models.dart';
import 'package:cashier/base/pages/outcome/clients.dart';
import 'package:cashier/services/statedatabase.dart';
import 'package:cashier/shared/sharedloading.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

bool loading = false;

class History extends StatefulWidget {
  const History({super.key});

  @override
  State<History> createState() => _HistoryState();
}

DocumentSnapshot<Map<String, dynamic>>? documents;

class _HistoryState extends State<History> {
  Future<void> getData() async {
    loading = true;
    documents = await StatsDatabase().statsCollection.doc('History').get();

    setState(() {
      loading = false;
    });
  }

  @override
  void initState() {
    getData();
    super.initState();
  }

  double _calculateTotalIncome(List<dynamic> history) {
    return history.fold(0.0, (sum, item) => sum + (item['got'] as num));
  }

  double _calculateTotalSales(List<dynamic> history) {
    return history.fold(0.0, (sum, item) => sum + (item['Total'] as num));
  }

  int _calculateTotalTransactions(List<dynamic> history) {
    return history.length;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    List<dynamic> history = documents == null ? [] : documents!['Content'];

    // Calculate metrics
    final totalIncome = _calculateTotalIncome(history);
    final totalSales = _calculateTotalSales(history);
    final totalTransactions = _calculateTotalTransactions(history);

    return loading
        ? const SharedLoading()
        : Scaffold(
            appBar: AppBar(
              title: const Text('التاريخ العام'),
              centerTitle: true,
              actions: [
                IconButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) => AlertDialog(
                        icon: const Icon(Icons.warning_rounded),
                        title: const Text('هل أنت متأكد؟'),
                        content: const Text('سيتم حذف جميع السجلات'),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            child: const Text('لا'),
                          ),
                          FilledButton(
                            onPressed: () {
                              StatsDatabase().clearHistory();
                              getData();
                              Navigator.of(context).pop();
                            },
                            child: const Text('نعم'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.delete_rounded),
                  tooltip: 'حذف التاريخ',
                ),
              ],
            ),
            body: RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  getData();
                });
              },
              child: CustomScrollView(
                slivers: [
                  // Metrics Section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _MetricCard(
                                  title: 'إجمالي المبيعات',
                                  value: NumberFormat.currency(symbol: 'DA ')
                                      .format(totalSales),
                                  icon: Icons.shopping_cart_rounded,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _MetricCard(
                                  title: 'إجمالي الدخل',
                                  value: NumberFormat.currency(symbol: 'DA ')
                                      .format(totalIncome),
                                  icon: Icons.account_balance_wallet_rounded,
                                  color: colorScheme.secondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _MetricCard(
                            title: 'عدد المعاملات',
                            value: totalTransactions.toString(),
                            icon: Icons.receipt_long_rounded,
                            color: colorScheme.tertiary,
                            fullWidth: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // History List
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = history[index];
                          final isIncome = item['got'] > 0;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: CircleAvatar(
                                backgroundColor: isIncome
                                    ? colorScheme.primary.withOpacity(0.1)
                                    : colorScheme.error.withOpacity(0.1),
                                child: Icon(
                                  isIncome
                                      ? Icons.arrow_upward_rounded
                                      : Icons.arrow_downward_rounded,
                                  color: isIncome
                                      ? colorScheme.primary
                                      : colorScheme.error,
                                ),
                              ),
                              title: Text(
                                item['Clientname'] ?? '',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormat('yyyy-MM-dd HH:mm:ss')
                                        .format(item['Date'].toDate()),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'المبلغ: ${NumberFormat.currency(symbol: 'DA ').format(item['Total'])}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: isIncome
                                              ? colorScheme.primary
                                              : colorScheme.error,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                              trailing: Text(
                                NumberFormat.currency(symbol: 'DA ')
                                    .format(item['got']),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: isIncome
                                          ? colorScheme.primary
                                          : colorScheme.error,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: Text(
                                        '${item['Sellername']} ==> ${item['Clientname']}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'التاريخ: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(item['Date'].toDate())}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium,
                                          ),
                                          const SizedBox(height: 16),
                                          const Text(
                                            'المنتجات:',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          ...item['Solditems']
                                              .map<Widget>((item) => Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            bottom: 8),
                                                    child: Text(
                                                      item ?? '',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium,
                                                    ),
                                                  ))
                                              .toList(),
                                          const SizedBox(height: 16),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'المبلغ المستلم:',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                              Text(
                                                NumberFormat.currency(
                                                        symbol: 'DA ')
                                                    .format(item['got']),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      color: isIncome
                                                          ? colorScheme.primary
                                                          : colorScheme.error,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        IconButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            Navigator.of(context).pushNamed(
                                                '/print',
                                                arguments: {
                                                  'outcome': item['Solditems']
                                                      .map((e) => Item(
                                                            id: '',
                                                            title: (e as String)
                                                                .split('x')[0],
                                                            sellprice:
                                                                double.parse((e)
                                                                    .split(
                                                                        ':')[1]
                                                                    .split(
                                                                        '/')[0]),
                                                            soldQuantity:
                                                                int.parse((e)
                                                                    .split(
                                                                        'x')[1]
                                                                    .split(
                                                                        '/')[0]),
                                                          ))
                                                      .toList(),
                                                  'total': item['Total'],
                                                  'client': Client(
                                                    id: '',
                                                    title: item['Clientname'],
                                                    dept: 0,
                                                  ),
                                                  'got': item['got'],
                                                  'user': item['Sellername'],
                                                });
                                          },
                                          icon: const Icon(Icons.print_rounded),
                                          tooltip: 'طباعة',
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                          },
                                          child: const Text('إغلاق'),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                          );
                        },
                        childCount: history.length,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool fullWidth;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        width: fullWidth ? double.infinity : null,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: color,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: color,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
