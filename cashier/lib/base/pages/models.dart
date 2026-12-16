import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Pages {
  final String title;
  final String route;
  final IconData icon;
  final Color color;

  Pages({
    required this.title,
    required this.route,
    required this.icon,
    required this.color,
  });
}

class Item {
  String id;
  String title;
  double? buyprice;
  double? sellprice;
  String? lable;
  int? quantity;
  int? soldQuantity;
  int? totalSoldQuantity;

  Item(
      {required this.title,
      required this.id,
      this.buyprice,
      this.sellprice,
      this.lable,
      this.quantity,
      this.soldQuantity,
      this.totalSoldQuantity});
  //refactoring some code
  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
        id: json['id'],
        title: json['title'],
        buyprice: json['buyprice'],
        sellprice: json['sellprice'],
        lable: json['lable'],
        quantity: json['quantity'],
        soldQuantity: json['soldQuantity'],
        totalSoldQuantity: json['totalSoldQuantity']);
  }
}

class AppUser {
  final String uid;
  String? name;
  String? role;
  Timestamp? date;
  num? totalIncome;

  AppUser(
      {required this.uid, this.role, this.name, this.date, this.totalIncome});
}
