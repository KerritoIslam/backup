import 'package:cloud_firestore/cloud_firestore.dart';
import 'stock2.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cashier/services/itemsdatabase.dart';

class Stock extends StatefulWidget {
  const Stock({super.key});
  @override
  State<Stock> createState() => _StockState();
}

class _StockState extends State<Stock> {
  @override
  Widget build(BuildContext context) {
    QuerySnapshot? documents = ((ModalRoute.of(context)!.settings.arguments)
        as Map<String, dynamic>)['items'];
    return StreamProvider<QuerySnapshot?>.value(
        value: DatabaseService().items,
        initialData: documents,
        child: Stock2());
  }
}
