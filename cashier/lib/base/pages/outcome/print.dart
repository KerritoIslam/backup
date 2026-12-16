import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cashier/base/pages/outcome/clients.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:intl/intl.dart';

class Printing extends StatefulWidget {
  const Printing({super.key});

  @override
  _PrintingState createState() => _PrintingState();
}

class _PrintingState extends State<Printing> {
  FlutterBluetoothSerial bluetooth = FlutterBluetoothSerial.instance;
  bool _connected = false;
  BluetoothDevice? _device;
  String tips = 'no device connect';
  StreamSubscription<BluetoothDiscoveryResult>? _discoveryStreamSubscription;
  List<BluetoothDiscoveryResult> results = [];
  BluetoothConnection? connection;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => initBluetooth());
  }

  @override
  void dispose() {
    _discoveryStreamSubscription?.cancel();
    connection?.dispose();
    super.dispose();
  }

  Future<void> initBluetooth() async {
    bool? isEnabled = await bluetooth.isEnabled;
    if (isEnabled ?? false) {
      startDiscovery();
    } else {
      await bluetooth.requestEnable();
      startDiscovery();
    }
  }

  void startDiscovery() {
    _discoveryStreamSubscription?.cancel();
    setState(() {
      results.clear();
    });

    _discoveryStreamSubscription = bluetooth.startDiscovery().listen((r) {
      setState(() {
        final existingIndex = results.indexWhere(
            (element) => element.device.address == r.device.address);
        if (existingIndex >= 0) {
          results[existingIndex] = r;
        } else {
          results.add(r);
        }
      });
    });

    _discoveryStreamSubscription?.onDone(() {
      setState(() {});
    });
  }

  Future<void> connectToDevice() async {
    if (_device == null) return;

    try {
      connection = await BluetoothConnection.toAddress(_device!.address);
      setState(() {
        _connected = true;
        tips = 'connect success';
      });
    } catch (e) {
      setState(() {
        tips = 'Error connecting: $e';
        _connected = false;
      });
    }
  }

  Future<void> disconnect() async {
    await connection?.close();
    setState(() {
      _connected = false;
      tips = 'disconnect success';
    });
  }

  Future<void> printReceipt(List<dynamic> outcome, Client client, double total,
      double got, String user) async {
    if (!_connected || connection == null) return;

    try {
      List<int> bytes = [];

      // Center align and bold for header
      bytes.addAll(utf8.encode('********************************\n'));
      bytes.addAll(utf8.encode('Nous vous remercions pour votre fidelite\n'));
      bytes.addAll(utf8.encode(
          'Date: ${DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now())}\n'));
      bytes.addAll(utf8.encode('Vendeur: $user\n'));
      bytes.addAll(utf8.encode('Client: ${client.title}\n'));
      bytes.addAll(utf8.encode('________________________________\n\n'));

      // Items
      for (var i = 0; i < outcome.length; i++) {
        var item = outcome[i];
        bytes.addAll(
            utf8.encode('${i + 1}. ${item.title} x${item.soldQuantity}\n'));
        bytes.addAll(
            utf8.encode('Qte:${item.soldQuantity} PU:${item.sellprice} '));
        bytes.addAll(utf8.encode(
            'MT:${(item.sellprice ?? 0) * (item.soldQuantity == null ? 0 : item.soldQuantity!.toDouble())}\n'));
      }

      bytes.addAll(utf8.encode('________________________________\n\n'));

      // Totals
      bytes.addAll(utf8.encode('Total: $total\n'));
      bytes.addAll(utf8.encode('Ancien credit: ${client.dept}\n'));
      bytes.addAll(utf8.encode('Paye: $got\n'));
      bytes.addAll(utf8
          .encode('Nouveau credit: ${(client.dept ?? 0) + total - got}\n\n'));

      bytes.addAll(utf8.encode('********************************\n'));
      bytes.addAll(utf8.encode('\n\n\n')); // Feed paper to tear off point

      Uint8List uint8List = Uint8List.fromList(bytes);
      connection!.output.add(uint8List);
      await connection!.output.allSent;

      setState(() {
        tips = 'Print completed';
      });
    } catch (e) {
      setState(() {
        tips = 'Error printing: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> outcome = (ModalRoute.of(context)!.settings.arguments
        as Map<String, dynamic>)['outcome'];
    Client client = (ModalRoute.of(context)!.settings.arguments
        as Map<String, dynamic>)['client'];
    double total = (ModalRoute.of(context)!.settings.arguments
        as Map<String, dynamic>)['total'];
    double got = (ModalRoute.of(context)!.settings.arguments
        as Map<String, dynamic>)['got'];
    String user = ((ModalRoute.of(context)?.settings.arguments)
        as Map<String, dynamic>)['user'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Printing'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          startDiscovery();
        },
        child: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 10),
                    child: Text(tips),
                  ),
                ],
              ),
              const Divider(),
              Column(
                children: results
                    .map(
                      (result) => ListTile(
                        title: Text(result.device.name ?? ''),
                        subtitle: Text(result.device.address),
                        onTap: () {
                          setState(() {
                            _device = result.device;
                          });
                        },
                        trailing: _device?.address == result.device.address
                            ? const Icon(Icons.check, color: Colors.green)
                            : null,
                      ),
                    )
                    .toList(),
              ),
              const Divider(),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 5, 20, 10),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        OutlinedButton(
                          onPressed: _connected
                              ? null
                              : () async {
                                  if (_device != null) {
                                    setState(() {
                                      tips = 'connecting...';
                                    });
                                    await connectToDevice();
                                  } else {
                                    setState(() {
                                      tips = 'please select device';
                                    });
                                  }
                                },
                          child: const Text('connect'),
                        ),
                        const SizedBox(width: 10.0),
                        OutlinedButton(
                          onPressed: _connected
                              ? () async {
                                  setState(() {
                                    tips = 'disconnecting...';
                                  });
                                  await disconnect();
                                }
                              : null,
                          child: const Text('disconnect'),
                        ),
                      ],
                    ),
                    const Divider(),
                    OutlinedButton(
                      onPressed: _connected
                          ? () =>
                              printReceipt(outcome, client, total, got, user)
                          : null,
                      child: const Text('print receipt'),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_discoveryStreamSubscription == null) {
            startDiscovery();
          } else {
            _discoveryStreamSubscription?.cancel();
            _discoveryStreamSubscription = null;
            setState(() {});
          }
        },
        backgroundColor:
            _discoveryStreamSubscription == null ? Colors.blue : Colors.red,
        child: Icon(
            _discoveryStreamSubscription == null ? Icons.search : Icons.stop),
      ),
    );
  }
}
