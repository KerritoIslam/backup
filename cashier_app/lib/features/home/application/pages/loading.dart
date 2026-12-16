import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:cashier/services/clientdatabase.dart';
import 'package:flutter/material.dart';

class Loading extends StatefulWidget {
  final AppUser user;
  const Loading({super.key, required this.user});

  @override
  State<Loading> createState() => _LoadingState();
}

class _LoadingState extends State<Loading> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Load items and clients data
      final itemsSnapshot = await DatabaseService().itemCollection.get();
      final clientsSnapshot = await ClientDataBaseService().clientCollection.get();
      
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {
            'items': itemsSnapshot,
            'clients': clientsSnapshot,
            'user': widget.user,
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading...'),
          ],
        ),
      ),
    );
  }
} 