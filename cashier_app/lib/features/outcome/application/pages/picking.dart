import 'package:flutter/material.dart';

class Picking extends StatelessWidget {
  const Picking({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اختيار'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('صفحة الاختيار - قيد التطوير'),
      ),
    );
  }
} 