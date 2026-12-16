import 'package:cashier/core/models/app_user.dart';
import 'package:flutter/material.dart';

class OtherHistory extends StatelessWidget {
  final AppUser user;
  
  const OtherHistory({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تاريخ آخر'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('صفحة التاريخ الآخر - قيد التطوير'),
      ),
    );
  }
} 