import 'package:flutter/material.dart';

class Pricing extends StatelessWidget {
  const Pricing({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التسعير'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('صفحة التسعير - قيد التطوير'),
      ),
    );
  }
} 