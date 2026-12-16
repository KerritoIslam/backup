import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/core/models/item.dart';
import 'package:cashier/core/models/navigation_item.dart';
import 'package:cashier/features/home/application/widgets/navigation_card.dart';
import 'package:cashier/features/auth/application/bloc/auth_bloc.dart';
import 'package:cashier/features/auth/application/bloc/auth_event.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cashier/features/profile/application/pages/profile_page.dart';
import 'package:cashier/features/clients/application/pages/client_management_page.dart';

class Home extends StatefulWidget {
  final AppUser user;
  
  const Home({super.key, required this.user});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool loading = false;

  @override
  void initState() {
    super.initState();
    loading = false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    // Get data from route arguments
    QuerySnapshot? documents = ModalRoute.of(context)!.settings.arguments == null
        ? null
        : (ModalRoute.of(context)!.settings.arguments
            as Map<String, dynamic>)['items'] as QuerySnapshot?;
    QuerySnapshot? clientsDocuments = documents == null
        ? null
        : (ModalRoute.of(context)!.settings.arguments
            as Map<String, dynamic>)['clients'] as QuerySnapshot?;
    
    print('Home - User: ${widget.user.name} 145SR');
    List<NavigationItem> navigationItems = [
      NavigationItem(
        title: 'شراء سلعة',
        icon: Icons.add_shopping_cart_rounded,
        route: '/income',
        color: colorScheme.primary,
      ),
      NavigationItem(
        title: 'بيع',
        icon: Icons.shopping_cart_checkout_rounded,
        route: '/clients',
        color: colorScheme.secondary,
      ),
      NavigationItem(
        title: 'المخزن',
        icon: Icons.inventory_2_rounded,
        route: '/stock',
        color: colorScheme.tertiary,
      ),
      NavigationItem(
        title: 'الإحصائيات',
        icon: Icons.analytics_rounded,
        route: '/stats',
        color: colorScheme.primaryContainer,
      ),
      NavigationItem(
        title: 'العملاء',
        icon: Icons.people,
        route: '/client-management',
        color: colorScheme.secondary,
      ),
    ];

    return loading
        ? const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          )
        : Scaffold(
            appBar: AppBar(
              title: Text(
                widget.user.name ?? 'User',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              centerTitle: true,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: Icon(
                    Icons.person_rounded,
                    color: colorScheme.onSurface,
                  ),
                  onPressed: () {
                    _showProfileBottomSheet(context, colorScheme);
                  },
                ),
              ],
            ),
            body: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرحباً ${widget.user.name ?? 'User'}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'اختر العملية المطلوبة',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1.2,
                        ),
                        itemCount: navigationItems.length,
                        itemBuilder: (context, index) {
                          final item = navigationItems[index];
                          return NavigationCard(
                            item: item,
                            onTap: () {
                              if (item.route == '/client-management') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const ClientManagementPage(),
                                  ),
                                );
                              } else {
                                Navigator.pushNamed(
                                  context,
                                  item.route,
                                  arguments: {
                                    'items': documents,
                                    'clients': clientsDocuments,
                                    'user': widget.user,
                                  },
                                );
                              }
                            },
                          );
                        },
                      ),
                    ),
                    StreamBuilder<QuerySnapshot>(
                      stream: getOperationHistoryStream(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Center(child: Text('Error: ${snapshot.error}'));
                        }
                        final docs = snapshot.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return const Center(child: Text('No operations found.'));
                        }
                        return ListView.builder(
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data = docs[index].data() as Map<String, dynamic>;
                            final type = data['type'];
                            final userId = data['userId'];
                            final client = data['client'];
                            final items = List<Map<String, dynamic>>.from((data['items'] as List<dynamic>?) ?? []);
                            final total = data['totalAmount'] ?? 0.0;
                            final paid = data['paidAmount'] ?? 0.0;
                            final paymentStatus = data['paymentStatus'];
                            final timestamp = data['timestamp'] as Timestamp?;
                            return ListTile(
                              title: Text('$type by $userId'),
                              subtitle: Text('Total: $total, Paid: $paid, Status: $paymentStatus'),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
  }

  void _showProfileBottomSheet(BuildContext context, ColorScheme colorScheme) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                Icons.person_outline_rounded,
                color: colorScheme.primary,
              ),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(user: widget.user),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(
                Icons.logout_rounded,
                color: colorScheme.error,
              ),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                setState(() {
                  loading = true;
                });
                
                // Trigger logout using BLoC
                context.read<AuthBloc>().add(SignOutRequested());
                
                setState(() {
                  loading = false;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> addOperationHistory({
  required String type, // 'sell' or 'purchase'
  required String userId,
  String? client,
  required List<Map<String, dynamic>> items, // [{name, qty, price}]
  required double totalAmount,
  required double paidAmount,
  required DateTime timestamp,
}) async {
  final paymentStatus = paidAmount == 0
      ? 'unpaid'
      : (paidAmount < totalAmount ? 'partial' : 'full');
  final data = {
    'type': type,
    'userId': userId,
    'client': client,
    'items': items,
    'totalAmount': totalAmount,
    'paidAmount': paidAmount,
    'paymentStatus': paymentStatus,
    'timestamp': Timestamp.fromDate(timestamp),
  };
  try {
    await FirebaseFirestore.instance.collection('operations_history').add(data);
    print('Operation history added: $data');
  } catch (e) {
    print('Error adding operation history: $e');
  }
}

Future<void> _handleAddOperationHistory() async {
  try {
    await addOperationHistory(
      type: 'sell',
      userId: 'user123',
      client: 'client456',
      items: [
        {'name': 'Item A', 'qty': 2, 'price': 100.0},
        {'name': 'Item B', 'qty': 1, 'price': 50.0},
      ],
      totalAmount: 250.0,
      paidAmount: 200.0,
      timestamp: DateTime.now(),
    );
    print('Operation history added successfully');
  } catch (e) {
    print('Error adding operation history: $e');
  }
}

Stream<QuerySnapshot> getOperationHistoryStream() {
  return FirebaseFirestore.instance
      .collection('operations_history')
      .orderBy('timestamp', descending: true)
      .snapshots();
} 