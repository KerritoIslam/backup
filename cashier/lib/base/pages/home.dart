import 'package:cashier/base/pages/models.dart';
import 'package:cashier/services/auth.dart';
import 'package:cashier/shared/sharedloading.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

bool loading = false;

class _HomeState extends State<Home> {
  @override
  void initState() {
    super.initState();
    loading = false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    QuerySnapshot? documents =
        ModalRoute.of(context)!.settings.arguments == null
            ? null
            : (ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>)['items'];
    QuerySnapshot? clientsDocuments = documents == null
        ? null
        : (ModalRoute.of(context)!.settings.arguments
            as Map<String, dynamic>)['clients'];
    AppUser? user = documents == null
        ? null
        : (ModalRoute.of(context)!.settings.arguments
            as Map<String, dynamic>)['user'];

    List<Pages> data = [
      Pages(
        title: 'شراء سلعة',
        icon: Icons.add_shopping_cart_rounded,
        route: '/income',
        color: colorScheme.primary,
      ),
      Pages(
        title: 'بيع',
        icon: Icons.shopping_cart_checkout_rounded,
        route: '/clients',
        color: colorScheme.secondary,
      ),
      Pages(
        title: 'المخزن',
        icon: Icons.inventory_2_rounded,
        route: '/stock',
        color: colorScheme.tertiary,
      ),
      Pages(
        title: 'الإحصائيات',
        icon: Icons.analytics_rounded,
        route: '/stats',
        color: colorScheme.primaryContainer,
      ),
    ];

    return loading
        ? const SharedLoading()
        : Scaffold(
            appBar: AppBar(
              title: Text(
                user!.name!,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: Icon(
                    Icons.person_rounded,
                    color: colorScheme.onSurface,
                  ),
                  onPressed: () {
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
                                await AuthService().signOut();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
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
                      'مرحباً ${user.name}',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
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
                        itemCount: data.length,
                        itemBuilder: (context, index) {
                          final item = data[index];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  item.route,
                                  arguments: {
                                    'items': documents,
                                    'clients': clientsDocuments,
                                    'user': user,
                                  },
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      item.color,
                                      item.color.withOpacity(0.8),
                                    ],
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      item.icon,
                                      size: 32,
                                      color: colorScheme.onPrimary,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      item.title,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: colorScheme.onPrimary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
  }
}
