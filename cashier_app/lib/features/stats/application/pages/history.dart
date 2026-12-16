import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:cashier/services/statedatabase.dart';
import 'package:cashier/features/printing/domain/models/printing_item.dart';
import 'package:cashier/features/printing/domain/models/printing_cart.dart';
import 'package:cashier/features/printing/domain/models/printing_client.dart';
import 'package:cashier/features/printing/domain/models/printing_user.dart';
import 'package:cashier/features/printing/application/bloc/printing_bloc.dart';
import 'package:cashier/features/printing/application/bloc/printing_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cashier/features/outcome/application/pages/printing.dart';

class History extends StatefulWidget {
  const History({super.key});

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  String? userRole;
  String? userName;
  bool _isClearingHistory = false;

  @override
  void initState() {
    super.initState();
    // Get user info from route arguments or set defaults for debugging
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      userRole = args?['userRole'] as String? ?? 'admin'; // Default to admin for debugging
      userName = args?['userName'] as String? ?? 'test_user'; // Default for debugging
      print('History: userRole=$userRole, userName=$userName');
    });
  }

  Color _getTypeColor(bool isSale) => isSale ? Colors.deepPurple : Colors.blue;
  Color _getPaymentColor(double paid, double total) {
    if (paid == 0) return Colors.red;
    if (paid < total) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('سجل العمليات'),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.clear_all),
                tooltip: 'مسح السجل',
                onPressed: _isClearingHistory ? null : () => _showClearHistoryDialog(context),
              ),
            ],
          ),
          body: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('stats').doc('History').snapshots(),
            builder: (context, snapshot) {
              print('History StreamBuilder: connectionState=${snapshot.connectionState}, hasError=${snapshot.hasError}, hasData=${snapshot.hasData}');
              
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                print('History StreamBuilder error: ${snapshot.error}');
                return Center(child: Text('خطأ: ${snapshot.error}'));
              }
              
              final data = snapshot.data?.data() as Map<String, dynamic>?;
              print('History data: $data');
              
              final content = data?['Content'] as List<dynamic>?;
              print('History content: $content');
              
              List<Map<String, dynamic>> allHistory = content?.cast<Map<String, dynamic>>() ?? [];
              print('History allHistory length: ${allHistory.length}');
              
              // For debugging, show all history regardless of user role
              // if (userRole != 'admin' && userRole != 'worker' && userName != null) {
              //   allHistory = allHistory.where((h) => h['user'] == userName).toList();
              // }
              
              if (allHistory.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: colorScheme.onSurfaceVariant),
                      const SizedBox(height: 16),
                      Text('لا يوجد عمليات', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      Text('userRole: $userRole, userName: $userName', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                );
              }
              
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: allHistory.length,
                itemBuilder: (context, index) {
                  final record = allHistory[allHistory.length - 1 - index]; // Newest first
                  print('History record $index: $record');
                  
                  final isSale = record['operationType'] == 'sell';
                  final total = (record['total'] as num?)?.toDouble() ?? 0;
                  final paid = (record['paid'] as num?)?.toDouble() ?? 0;
                  final items = record['items'] as List<dynamic>? ?? [];
                  final client = record['client'] ?? '';
                  final user = record['user'] ?? '';
                  final timestamp = record['timestamp'];
                  final date = timestamp is Timestamp ? timestamp.toDate() : null;
                  final paymentColor = paid == 0 ? Colors.red : (paid < total ? Colors.orange : Colors.green);
                  final typeColor = isSale ? Colors.green : Colors.blue;
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ExpansionTile(
                      leading: Icon(isSale ? Icons.shopping_cart : Icons.add_shopping_cart, color: typeColor),
                      title: Row(
                        children: [
                          Text(isSale ? 'بيع' : 'شراء', style: TextStyle(fontWeight: FontWeight.bold, color: typeColor)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: paymentColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              paid == 0
                                  ? 'غير مدفوع'
                                  : paid < total
                                      ? 'مدفوع جزئياً'
                                      : 'مدفوع بالكامل',
                              style: TextStyle(
                                color: paymentColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isSale && client != null)
                            Text('الزبون: $client', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                          Text('المستخدم: $user', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                          if (date != null)
                            Text('التاريخ: ${_formatDate(date)}', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                          Text('المجموع: ${total.toStringAsFixed(2)} دج', style: TextStyle(color: colorScheme.primary)),
                          Text('المدفوع: ${paid.toStringAsFixed(2)} دج', style: TextStyle(color: paymentColor)),
                          if (isSale && paid < total)
                            Text('المتبقي: ${(total - paid).toStringAsFixed(2)} دج', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('العناصر:', style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
                              const SizedBox(height: 8),
                              ...List.generate(
                                items.length > 4 ? 4 : items.length,
                                (i) {
                                  final item = items[i];
                                  if (item == null) return const SizedBox.shrink();
                                  if (item is Map<String, dynamic>) {
                                    final title = item['title'] ?? '';
                                    final qty = item['quantity'] ?? 0;
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text('$title × $qty', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                                    );
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(item.toString(), style: TextStyle(color: colorScheme.onSurfaceVariant)),
                                  );
                                },
                              ),
                              if (items.length > 4)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text('+${items.length - 4} عناصر أخرى', style: TextStyle(color: colorScheme.primary)),
                                ),
                              if (isSale)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.print),
                                    label: const Text('طباعة'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: colorScheme.secondary,
                                      foregroundColor: colorScheme.onSecondary,
                                    ),
                                    onPressed: () {
                                      _navigateToPrintingPage(record);
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
        // Loading overlay
        if (_isClearingHistory)
          Container(
            color: Colors.black54,
            child: const Center(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('جاري مسح السجل...'),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _navigateToPrintingPage(Map<String, dynamic> record) {
    try {
      // Debug: Print the complete record structure
      print('History - Complete record structure:');
      record.forEach((key, value) {
        print('  $key: $value (${value.runtimeType})');
      });
      
      final items = record['items'] as List<dynamic>? ?? [];
      final total = (record['total'] as num?)?.toDouble() ?? 0;
      final paid = (record['paid'] as num?)?.toDouble() ?? 0;
      final client = (record['client'] as String?) ?? '';
      final user = (record['user'] as String?) ?? '';
      
      // Check for additional name fields
      final clientName = (record['clientName'] as String?) ?? client;
      final userName = (record['userName'] as String?) ?? user;
      final sellername = (record['sellername'] as String?) ?? userName;
      final clientname = (record['clientname'] as String?) ?? clientName;
      
      // Get debt information from the saved record
      final oldDebt = (record['oldDebt'] as num?)?.toDouble() ?? 0.0;
      final newDebt = (record['newDebt'] as num?)?.toDouble() ?? (total - paid);
      
      // Use the best available names
      final finalClientName = clientname.isNotEmpty ? clientname : 
                             clientName.isNotEmpty ? clientName : 
                             client.isNotEmpty ? client : 'زبون';
      final finalUserName = sellername.isNotEmpty ? sellername : 
                           userName.isNotEmpty ? userName : 
                           user.isNotEmpty ? user : 'البائع';
      
      // Debug: Print the extracted names and debt
      print('History - Name extraction:');
      print('  Original client: "$client"');
      print('  Original user: "$user"');
      print('  clientName: "$clientName"');
      print('  userName: "$userName"');
      print('  sellername: "$sellername"');
      print('  clientname: "$clientname"');
      print('  Final client: "$finalClientName"');
      print('  Final user: "$finalUserName"');
      print('  Total: $total');
      print('  Paid: $paid');
      print('  Old Debt: $oldDebt');
      print('  New Debt: $newDebt');
      print('  Items count: ${items.length}');
      
      // Convert items to PrintingItem format
      final printingItems = items.map((item) {
        print('History - Processing item: $item');
        
        if (item is Map<String, dynamic>) {
          final title = (item['title'] as String?) ?? '';
          final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
          
          // Try to get price from different possible fields
          double price = 0.0;
          if (item['price'] != null) {
            price = (item['price'] as num?)?.toDouble() ?? 0.0;
          } else if (item['sellprice'] != null) {
            price = (item['sellprice'] as num?)?.toDouble() ?? 0.0;
          } else if (item['buyprice'] != null) {
            price = (item['buyprice'] as num?)?.toDouble() ?? 0.0;
          }
          
          // Calculate line total
          double lineTotal = 0.0;
          if (item['lineTotal'] != null) {
            lineTotal = (item['lineTotal'] as num?)?.toDouble() ?? 0.0;
          } else {
            lineTotal = price * quantity;
          }
          
          print('History - Item converted: title="$title", qty=$quantity, price=$price, lineTotal=$lineTotal');
          
          return PrintingItem(
            title: title,
            soldQuantity: quantity,
            unitPrice: price,
            lineTotal: lineTotal,
          );
        }
        // Fallback for string items
        print('History - Item is string: $item');
        return PrintingItem(
          title: item.toString(),
          soldQuantity: 1,
          unitPrice: 0.0,
          lineTotal: 0.0,
        );
      }).toList();
      
      // Create PrintingCart with proper names
      final printingCart = PrintingCart(
        items: printingItems,
        total: total,
        paid: paid,
        rest: total - paid,
        client: PrintingClient(
          id: 'client_${DateTime.now().millisecondsSinceEpoch}',
          name: finalClientName,
          debt: total - paid,
        ),
        seller: PrintingUser(
          id: 'seller_${DateTime.now().millisecondsSinceEpoch}',
          name: finalUserName,
        ),
        debt: total - paid,
        oldDebt: oldDebt,
        newDebt: newDebt,
      );
      
      print('History - Created PrintingCart:');
      print('Client name: "${printingCart.client.name}"');
      print('Seller name: "${printingCart.seller.name}"');
      print('Total items: ${printingCart.items.length}');
      print('Cart total: ${printingCart.total}');
      print('Cart paid: ${printingCart.paid}');
      
      // Navigate to printing page with BlocProvider
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) {
              final bloc = PrintingBloc();
              bloc.add(LoadCartData(printingCart));
              return bloc;
            },
            child: const Printing(),
          ),
        ),
      );
    } catch (e) {
      print('Error navigating to printing page: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في فتح صفحة الطباعة: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showClearHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('مسح سجل العمليات'),
          content: const Text(
            'هل أنت متأكد أنك تريد مسح جميع سجلات العمليات؟\n'
            'لا يمكن التراجع عن هذا الإجراء.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await _clearHistory();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('مسح السجل'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _clearHistory() async {
    try {
      // Set loading state
      setState(() {
        _isClearingHistory = true;
      });

      // Clear the history from Firestore
      await FirebaseFirestore.instance.collection('stats').doc('History').update({
        'Content': [],
      });

      // Add a small delay to ensure the StreamBuilder updates
      await Future.delayed(const Duration(milliseconds: 500));

      // Clear loading state
      if (mounted) {
        setState(() {
          _isClearingHistory = false;
        });
      }

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم مسح سجل العمليات بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Clear loading state
      if (mounted) {
        setState(() {
          _isClearingHistory = false;
        });
      }

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في مسح السجل: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
} 