import 'dart:async';
import 'dart:convert';
import 'package:cashier/core/models/app_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bluetooth_print_plus/bluetooth_print_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../printing/application/bloc/printing_bloc.dart';
import '../../../printing/application/bloc/printing_state.dart';
import '../../../printing/application/bloc/printing_event.dart';
import '../../../printing/domain/models/printing_item.dart';





class Printing extends StatefulWidget {
  const Printing({Key? key}) : super(key: key);

  @override
  State<Printing> createState() => _PrintingState();
}

class _PrintingState extends State<Printing> {
  bool _connected = false;
  BluetoothDevice? _device;
  String tips = 'لا يوجد اتصال بالطابعة';
  String? lastSoldUserName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => initBluetooth());
  }

  Future<void> initBluetooth() async {
    BluetoothPrintPlus.startScan(timeout: Duration(seconds: 4));
    bool isConnected = await BluetoothPrintPlus.isConnected ?? false;
    setState(() {
      _connected = isConnected;
      tips = isConnected ? 'تم الاتصال بنجاح' : 'لا يوجد اتصال بالطابعة';
    });
  }

  Future<void> printFinalReceipt(List<PrintingItem> items, double total) async {
    try {
      // Debug: print cart items to console
      debugPrint('--- Printing Cart Items ---');
      for (final item in items) {
        debugPrint('Item: title=${item.title}, qty=${item.soldQuantity}, total=${item.lineTotal}');
      }
      debugPrint('--- End of Cart Items ---');
      
      // Check connection status first
      bool isConnected = await BluetoothPrintPlus.isConnected ?? false;
      if (!isConnected) {
        throw Exception('Printer not connected. Please connect to a printer first.');
      }
      
      // Get cart data for seller and client info
      final cart = context.read<PrintingBloc>().state.cart;
      final sellerName = _convertToAsciiSafe(cart?.seller.name ?? 'Seller');
      final clientName = _convertToAsciiSafe(cart?.client.name ?? 'Client');
      final paid = cart?.paid ?? 0.0;
      final rest = cart?.rest ?? total;
      final oldDebt = cart?.oldDebt ?? 0.0;
      final newDebt = cart?.newDebt ?? 0.0;
      
      // Debug: Print the actual names being used
      debugPrint('--- Receipt Names ---');
      debugPrint('Seller: ${cart?.seller.name} -> $sellerName');
      debugPrint('Client: ${cart?.client.name} -> $clientName');
      debugPrint('Old Debt: $oldDebt');
      debugPrint('New Debt: $newDebt');
      debugPrint('--- End Receipt Names ---');
      
      // Header
      List<int> bytes = [];
      bytes += ascii.encode('******** SALES RECEIPT ********\n');
      bytes += ascii.encode('seller name : $sellerName\n');
      bytes += ascii.encode('client name : $clientName\n');
      bytes += ascii.encode('Item            Qty | Total\n');
      bytes += ascii.encode('-------------------------------\n');
      
      // Items
      for (final item in items) {
        final name = _convertToAsciiSafe(item.title);
        final qty = item.soldQuantity.toString();
        final lineTotal = item.lineTotal.toStringAsFixed(2);
        
        // Format: Item name (max 12 chars) + Qty (3 chars) + || + Total (8 chars)
        final line = '${name.padRight(12).substring(0, 12)}'
                     ' || '
                     '${qty.padLeft(3)}'
                     ' | '
                     '${lineTotal.padLeft(8)}\n';
        bytes += ascii.encode(line);
      }
      
      bytes += ascii.encode('-------------------------------\n');
      bytes += ascii.encode('TOTAL:'.padLeft(22) + total.toStringAsFixed(2).padLeft(10) + '\n');
      bytes += ascii.encode('Paid:'.padLeft(22) + paid.toStringAsFixed(2).padLeft(10) + '\n');
      bytes += ascii.encode('Rest:'.padLeft(22) + rest.toStringAsFixed(2).padLeft(10) + '\n');
      if (oldDebt > 0 || newDebt > 0) {
        bytes += ascii.encode('Old Debt:'.padLeft(22) + oldDebt.toStringAsFixed(2).padLeft(10) + '\n');
        bytes += ascii.encode('New Debt:'.padLeft(22) + newDebt.toStringAsFixed(2).padLeft(10) + '\n');
      }
      bytes += ascii.encode('\n');
      
      // Add some delay before writing to ensure connection is stable
      await Future.delayed(Duration(milliseconds: 500));
      
      // Write data in smaller chunks to avoid buffer overflow
      const int chunkSize = 64; // Smaller chunks for better reliability
      for (int i = 0; i < bytes.length; i += chunkSize) {
        final end = (i + chunkSize < bytes.length) ? i + chunkSize : bytes.length;
        final chunk = bytes.sublist(i, end);
        
        await BluetoothPrintPlus.write(Uint8List.fromList(chunk));
        
        // Small delay between chunks
        if (end < bytes.length) {
          await Future.delayed(Duration(milliseconds: 100));
        }
      }
      
      // Add final line feed and cut paper command
      await Future.delayed(Duration(milliseconds: 200));
      await BluetoothPrintPlus.write(Uint8List.fromList([0x0A, 0x0A, 0x0A])); // Line feeds
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Receipt printed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
      
    } catch (e) {
      debugPrint('Printing error: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Printing failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () => printFinalReceipt(items, total),
            ),
          ),
        );
      }
      
      // Try to reconnect if connection was lost
      if (e.toString().contains('socket closed') || e.toString().contains('connection')) {
        setState(() {
          _connected = false;
          tips = 'Connection lost. Please reconnect to printer.';
        });
      }
    }
  }

  // Helper function to convert Arabic text to ASCII-safe English
  String _convertToAsciiSafe(String text) {
    // Common Arabic to English mappings
    final arabicToEnglish = {
      'زبون': 'Client',
      'البائع': 'Seller',
      'مستخدم': 'User',
      'فاتورة': 'Receipt',
      'بيع': 'Sale',
      'شراء': 'Purchase',
      'مجموع': 'Total',
      'مدفوع': 'Paid',
      'متبقي': 'Rest',
      'كمية': 'Quantity',
      'سعر': 'Price',
      'عنصر': 'Item',
    };
    
    // Check if the text matches any Arabic mapping
    for (final entry in arabicToEnglish.entries) {
      if (text.contains(entry.key)) {
        return text.replaceAll(entry.key, entry.value);
      }
    }
    
    // If no mapping found, try to keep only ASCII characters
    return text.replaceAll(RegExp(r'[^\x00-\x7F]'), '');
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final user = args?['user'] as AppUser?;
    final clientName = args?['clientName'] ?? '---';
    final userName = args?['userName'] ?? user?.name ?? '---';
    return BlocBuilder<PrintingBloc, PrintingState>(
      builder: (context, state) {
        final cart = state.cart;
        final items = cart?.items;
        
        // Use cart data for names if available, otherwise fall back to route arguments
        final displayClientName = cart?.client.name.isNotEmpty == true ? cart!.client.name : clientName;
        final displaySellerName = cart?.seller.name.isNotEmpty == true ? cart!.seller.name : userName;
        
        // Debug information
        debugPrint('Printing page - Cart: ${cart?.items.length ?? 0} items');
        debugPrint('Printing page - Total: ${cart?.total ?? 0}');
        debugPrint('Printing page - Client: $displayClientName');
        debugPrint('Printing page - Seller: $displaySellerName');
        debugPrint('Printing page - Old Debt: ${cart?.oldDebt ?? 'null'}');
        debugPrint('Printing page - New Debt: ${cart?.newDebt ?? 'null'}');
        debugPrint('Printing page - Cart object: $cart');
        debugPrint('Printing page - Cart debt values: oldDebt=${cart?.oldDebt}, newDebt=${cart?.newDebt}');
        debugPrint('Printing page - Cart debt field: ${cart?.debt}');
        
        if (items == null || items.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('طباعة'), centerTitle: true),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('لا توجد عناصر في السلة'),
                  SizedBox(height: 16),
                  Text('Cart items: ${items?.length ?? 0}'),
                  Text('Cart total: ${cart?.total ?? 0}'),
                ],
              ),
            ),
          );
        }
        // Show print button, etc.
        return Scaffold(
          appBar: AppBar(title: const Text('طباعة'), centerTitle: true),
          body: RefreshIndicator(
            onRefresh: () => BluetoothPrintPlus.startScan(timeout: Duration(seconds: 4)),
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                    child: Row(
                      children: [
                        Icon(Icons.person, color: Colors.blueGrey),
                        SizedBox(width: 8),
                        Text('الزبون: $displayClientName', style: TextStyle(fontWeight: FontWeight.bold)),
                        Spacer(),
                        Icon(Icons.store, color: Colors.blueGrey),
                        SizedBox(width: 8),
                        Text('البائع: $displaySellerName', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  // Debt Information Header
                  if (cart?.oldDebt != null || cart?.newDebt != null)
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'معلومات الدين',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade800,
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'الدين السابق',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    Text(
                                      '${cart?.oldDebt?.toStringAsFixed(2) ?? '0.00'} دج',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'الدين الجديد',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    Text(
                                      '${cart?.newDebt?.toStringAsFixed(2) ?? '0.00'} دج',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  // Cart Items List
                  Container(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'عناصر الفاتورة',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              // Header row
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(8),
                                    topRight: Radius.circular(8),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: Text(
                                        'المنتج',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        'الكمية',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'المجموع',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Items list
                              ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  final item = items[index];
                                  return Container(
                                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: index < items.length - 1 
                                          ? BorderSide(color: Colors.grey.shade200) 
                                          : BorderSide.none,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 5,
                                          child: Text(
                                            item.title,
                                            style: TextStyle(fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Text(
                                            '${item.soldQuantity}',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            '${item.lineTotal.toStringAsFixed(2)} دج',
                                            textAlign: TextAlign.end,
                                            style: TextStyle(fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'المجموع:',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${cart?.total.toStringAsFixed(2) ?? '0.00'} دج',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              // Always show debt fields for debugging and clarity
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'الدين السابق:',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.orange.shade700,
                                    ),
                                  ),
                                  Text(
                                    '${cart?.oldDebt?.toStringAsFixed(2) ?? '0.00'} دج',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.orange.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'الدين الجديد:',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                                  Text(
                                    '${cart?.newDebt?.toStringAsFixed(2) ?? '0.00'} دج',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              // Debug information (can be removed later)
                              if (cart?.oldDebt != null || cart?.newDebt != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Container(
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'معلومات التصحيح:',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                        Text(
                                          'الدين السابق: ${cart?.oldDebt ?? 'null'}',
                                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                        ),
                                        Text(
                                          'الدين الجديد: ${cart?.newDebt ?? 'null'}',
                                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                        child: Text(tips),
                      ),
                    ],
                  ),
                  Divider(),
                  StreamBuilder<List<BluetoothDevice>>(
                    stream: BluetoothPrintPlus.scanResults,
                    initialData: [],
                    builder: (c, snapshot) => Column(
                      children: snapshot.data!.map((d) => ListTile(
                        title: Text(d.name ?? ''),
                        subtitle: Text(d.address ?? ''),
                        onTap: () async {
                          setState(() {
                            _device = d;
                          });
                        },
                        trailing: _device != null && _device!.address == d.address
                            ? Icon(Icons.check, color: Colors.green)
                            : null,
                      )).toList(),
                    ),
                  ),
                  Divider(),
                  Container(
                    padding: EdgeInsets.fromLTRB(20, 5, 20, 10),
                    child: Column(
                      children: <Widget>[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 110,
                              child: OutlinedButton(
                                child: Text('اتصل'),
                                onPressed: _connected
                                    ? null
                                    : () async {
                                        if (_device != null && _device!.address != null) {
                                          setState(() {
                                            tips = 'جاري الاتصال...';
                                          });
                                          
                                          try {
                                            await BluetoothPrintPlus.connect(_device!);
                                            
                                            // Wait a bit for connection to stabilize
                                            await Future.delayed(Duration(seconds: 2));
                                            
                                            bool isConnected = await BluetoothPrintPlus.isConnected ?? false;
                                            setState(() {
                                              _connected = isConnected;
                                              tips = isConnected ? 'تم الاتصال بنجاح' : 'فشل الاتصال';
                                            });
                                            
                                            if (!isConnected) {
                                              // Try to disconnect and reconnect
                                              await BluetoothPrintPlus.disconnect();
                                              await Future.delayed(Duration(seconds: 1));
                                              await BluetoothPrintPlus.connect(_device!);
                                              
                                              isConnected = await BluetoothPrintPlus.isConnected ?? false;
                                              setState(() {
                                                _connected = isConnected;
                                                tips = isConnected ? 'تم الاتصال بنجاح' : 'فشل الاتصال';
                                              });
                                            }
                                          } catch (e) {
                                            debugPrint('Connection error: $e');
                                            setState(() {
                                              _connected = false;
                                              tips = 'خطأ في الاتصال: ${e.toString()}';
                                            });
                                          }
                                        } else {
                                          setState(() {
                                            tips = 'يرجى اختيار طابعة';
                                          });
                                        }
                                      },
                              ),
                            ),
                            SizedBox(width: 8),
                            SizedBox(
                              width: 110,
                              child: OutlinedButton(
                                child: Text('قطع الاتصال'),
                                onPressed: _connected
                                    ? () async {
                                        setState(() {
                                          tips = 'جاري قطع الاتصال...';
                                        });
                                        await BluetoothPrintPlus.disconnect();
                                        setState(() {
                                          _connected = false;
                                          tips = 'تم قطع الاتصال';
                                        });
                                      }
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        Divider(),
                        OutlinedButton(
                          child: Text('طباعة الفاتورة'),
                          onPressed: _connected && cart != null ? () async {
                            if (cart != null) {
                              await printFinalReceipt(cart.items, cart.total);
                              context.read<PrintingBloc>().add(PrintReceipt());
                            }
                          } : null,
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          floatingActionButton: StreamBuilder<bool>(
            stream: BluetoothPrintPlus.isScanning,
            initialData: false,
            builder: (c, snapshot) {
              if (snapshot.data == true) {
                return FloatingActionButton(
                  child: Icon(Icons.stop),
                  onPressed: () => BluetoothPrintPlus.stopScan(),
                  backgroundColor: Colors.red,
                );
              } else {
                return FloatingActionButton(
                    child: Icon(Icons.search),
                    onPressed: () => BluetoothPrintPlus.startScan(timeout: Duration(seconds: 4)));
              }
            },
          ),
        );
      },
    );
  }
}