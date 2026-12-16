import 'package:cashier/core/models/app_user.dart';
import 'package:flutter/material.dart';

class PersonalHistory extends StatelessWidget {
  final AppUser user;
  
  const PersonalHistory({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التاريخ الشخصي'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('صفحة التاريخ الشخصي - قيد التطوير'),
      ),
    );
  }
} 