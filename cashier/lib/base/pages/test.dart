import 'dart:convert';

import 'package:cashier/base/pages/models.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Testt extends StatefulWidget {
  const Testt({super.key});

  @override
  State<Testt> createState() => _TesttState();
}

List _data = [];
List<Item> items = [];
Future<void> readData() async {
  final response = await rootBundle.loadString('assets/simple.json');
  final _result = await json.decode(response);
  _data = _result['_items'];
}

class _TesttState extends State<Testt> {
  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test'),
      ),
      body: Center(
        child: Center(
            child: ElevatedButton(
                onPressed: () async {
                  await readData();
                  items = _data.map((e) {
                    return Item(
                      id: e["productCode"],
                      title: e["name"],
                      buyprice: e["pvttc"],
                      sellprice: 0,
                      lable: '',
                      quantity: e["qte"],
                      totalSoldQuantity: 0,
                    );
                  }).toList();
                  print(items.length);
                },
                child: Text('Test'))),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          for (var i = 0; i < items.length; i++) {
            DatabaseService().updateItem(
              id: items[i].id,
              title: items[i].title,
              buyprice: items[i].buyprice,
              sellprice: items[i].sellprice,
              lable: items[i].lable,
              quantity: items[i].quantity,
              totalSoldQuantity: items[i].totalSoldQuantity,
            );
          }
        },
        child: const Icon(Icons.save),
      ),
    );
  }
}
