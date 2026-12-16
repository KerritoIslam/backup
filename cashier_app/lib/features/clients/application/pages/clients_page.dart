import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/features/auth/application/bloc/auth_state.dart';
import 'package:cashier/features/auth/domain/entities/user_entity.dart';
import 'package:cashier/features/clients/application/bloc/clients_bloc.dart';
import 'package:cashier/features/clients/application/bloc/clients_event.dart';
import 'package:cashier/features/clients/application/bloc/clients_state.dart';
import 'package:cashier/features/clients/domain/entities/client_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cashier/core/di/locator.dart';
import 'package:cashier/features/auth/application/bloc/auth_bloc.dart';
import 'package:cashier/features/printing/application/bloc/printing_bloc.dart';
import 'package:cashier/features/printing/application/bloc/printing_event.dart';
import 'package:cashier/features/printing/domain/models/printing_cart.dart';
import 'package:cashier/features/printing/domain/models/printing_user.dart';
import 'package:cashier/features/printing/domain/models/printing_client.dart';
import 'package:cashier/core/models/item.dart';
import 'package:cashier/features/printing/domain/models/printing_item.dart';
import 'package:cashier/features/clients/data/models/client_model.dart';
import 'package:cashier/features/clients/data/datasources/clients_remote_datasource.dart';
import 'package:provider/provider.dart';
import '../../../../main.dart';

class ClientsPage extends StatefulWidget {
  final AppUser user;
  
  const ClientsPage({super.key, required this.user});

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  TextEditingController uiNameController = TextEditingController();
  TextEditingController receiptNameController = TextEditingController();
  List<ClientEntity> _lastLoadedClients = [];

  @override
  void initState() {
    super.initState();
    print('ClientsPage - Initializing with user: ${widget.user.name}');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final authState = context.watch<AuthBloc>().state;
    UserEntity? user;
    if (authState is Authenticated) {
      user = authState.user;
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('الزبائن'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              // Save the parent context for Bloc access
              final parentContext = context;

              await showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (context) {
                  return _AddClientSheet(parentContext: parentContext);
                },
              );
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: BlocListener<ClientsBloc, ClientsState>(
        listener: (context, state) {
          if (state is ClientOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: BlocBuilder<ClientsBloc, ClientsState>(
        builder: (context, state) {
          print('ClientsPage - Current state: ${state.runtimeType}');
          
          // Load clients if this is the initial state
          if (state is ClientsInitial) {
            print('ClientsPage - Initial state, loading clients...');
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.read<ClientsBloc>().add(LoadClients());
            });
            return const Center(child: CircularProgressIndicator());
          }
          
          if (state is ClientsLoading) {
            print('ClientsPage - Loading clients...');
            return const Center(child: CircularProgressIndicator());
          } else if (state is ClientsError) {
            print('ClientsPage - Error: ${state.message}');
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                'حدث خطأ: ${state.message}',
                style: TextStyle(color: colorScheme.error),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ClientsBloc>().add(LoadClients());
                    },
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          } else if (state is ClientsLoaded) {
            print('ClientsPage - Loaded ${state.clients.length} clients');
              _lastLoadedClients = state.clients;
            if (state.clients.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 64,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'لا يوجد زبائن',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'اضغط على زر الإضافة لإضافة زبون جديد',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              );
            }

            // Sort clients by title
            final sortedClients = List<ClientEntity>.from(state.clients)
              ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

            final scrollController = ScrollController();

              return ListView.builder(
                controller: scrollController,
                itemCount: sortedClients.length,
                itemBuilder: (context, index) {
                  return _buildClientCard(context, sortedClients[index], colorScheme);
                },
              );
            } else if (state is ClientOperationSuccess && _lastLoadedClients.isNotEmpty) {
              // Show the last loaded list after a successful operation
              final sortedClients = List<ClientEntity>.from(_lastLoadedClients)
                ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
              final scrollController = ScrollController();
              return ListView.builder(
                controller: scrollController,
              itemCount: sortedClients.length,
              itemBuilder: (context, index) {
                return _buildClientCard(context, sortedClients[index], colorScheme);
              },
            );
          }
          
          print('ClientsPage - Unknown state: ${state.runtimeType}, showing no data message');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.help_outline,
                  size: 64,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  'لا توجد بيانات',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'حالة غير معروفة: ${state.runtimeType}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          );
        },
        ),
      ),
    );
  }

  Widget _buildClientCard(BuildContext context, ClientEntity client, ColorScheme colorScheme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          // Set the global client before navigating
          Provider.of<GlobalClient>(context, listen: false).setClient(client);
          Navigator.pushNamed(context, '/clients/outcome',
              arguments: {
                'client': client,
                'user': widget.user,
              });
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      client.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (client.phone != null)
                        IconButton(
                          icon: Icon(
                            Icons.phone_rounded,
                            color: colorScheme.primary,
                          ),
                          onPressed: () async {
                            final phoneUri = Uri.parse('tel:${client.phone}');
                            if (await canLaunchUrl(phoneUri)) {
                              await launchUrl(phoneUri);
                            }
                          },
                        ),
                      IconButton(
                        icon: Icon(
                          Icons.edit_rounded,
                          color: colorScheme.primary,
                        ),
                        onPressed: () {
                          _showEditDialog(context, client);
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: colorScheme.error,
                        ),
                        onPressed: () {
                          _showDeleteDialog(context, client);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (client.phone != null && client.phone!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.phone_outlined,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        client.phone!,
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'الدين: ${client.dept} دج',
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, ClientEntity client) {
    final colorScheme = Theme.of(context).colorScheme;
    final parentContext = context;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'حذف الزبون',
            style: TextStyle(color: colorScheme.onSurface),
          ),
          content: Text(
            'هل تريد حذف الزبون؟',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'الغاء',
                style: TextStyle(color: colorScheme.primary),
              ),
            ),
            TextButton(
              onPressed: () {
                parentContext.read<ClientsBloc>().add(DeleteClient(client.id));
                Navigator.of(context).pop();
              },
              child: Text(
                'تأكيد',
                style: TextStyle(color: colorScheme.error),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, ClientEntity client) {
    final colorScheme = Theme.of(context).colorScheme;
    final parentContext = context;
    
    // Get receipt name from editedItems if available
    String receiptName = client.title; // Default to title
    if (client.editedItems != null && client.editedItems!.isNotEmpty) {
      for (final item in client.editedItems!) {
        if (item['receiptName'] != null) {
          receiptName = item['receiptName'] as String;
          break;
        }
      }
    }
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _EditClientDialog(
          client: client,
          receiptName: receiptName,
          parentContext: parentContext,
        );
      },
    );
  }

  void _navigateToPrintingPage(BuildContext context, List<Item> cart, double total, double paid, double debt, String clientId, String clientName, UserEntity user) {
    final printingCart = PrintingCart(
      items: cart.map((item) => PrintingItem(
        title: item.title,
        soldQuantity: item.soldQuantity ?? 0,
        unitPrice: item.sellprice ?? 0.0,
        lineTotal: (item.sellprice ?? 0.0) * (item.soldQuantity ?? 0),
      )).toList(),
      total: total,
      paid: paid,
      rest: total - paid,
      client: PrintingClient(id: clientId, name: clientName, phone: null, debt: debt),
      seller: PrintingUser(id: user.uid, name: user.name ?? ''),
      debt: debt,
      oldDebt: 0.0,
      newDebt: debt,
    );
    
    print('Clients page - Printing debt info:');
    print('  Client debt: $debt');
    print('  Old debt: 0.0 (no change)');
    print('  New debt: $debt (current amount)');
    
    context.read<PrintingBloc>().add(LoadCartData(printingCart));
    Navigator.of(context).pushNamed('/printing');
  }
}

class _AddClientSheet extends StatefulWidget {
  final BuildContext parentContext;
  const _AddClientSheet({required this.parentContext});

  @override
  State<_AddClientSheet> createState() => _AddClientSheetState();
}

class _AddClientSheetState extends State<_AddClientSheet> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final receiptNameController = TextEditingController();
  final deptController = TextEditingController(text: '0');
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    receiptNameController.dispose();
    deptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16, right: 16, top: 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'اسم الزبون (للواجهة)'),
              validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: phoneController,
              decoration: InputDecoration(labelText: 'رقم الهاتف'),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: receiptNameController,
                    decoration: InputDecoration(labelText: 'اسم الفاتورة'),
                    validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.copy),
                  tooltip: 'نسخ اسم الواجهة',
                  onPressed: () {
                    receiptNameController.text = nameController.text;
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: deptController,
              decoration: InputDecoration(labelText: 'الدين'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final client = ClientModel(
                    id: '',
                    title: nameController.text,
                    phone: phoneController.text.isEmpty ? null : phoneController.text,
                    dept: double.tryParse(deptController.text) ?? 0.0,
                    editedItems: [
                      {'receiptName': receiptNameController.text}
                    ],
                  );
                  await ClientsRemoteDataSourceImpl().addClient(client);
                  widget.parentContext.read<ClientsBloc>().add(LoadClients());
                  Navigator.of(context).pop();
                }
              },
              child: Text('إضافة'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _EditClientDialog extends StatefulWidget {
  final ClientEntity client;
  final String receiptName;
  final BuildContext parentContext;
  
  const _EditClientDialog({
    required this.client,
    required this.receiptName,
    required this.parentContext,
  });

  @override
  State<_EditClientDialog> createState() => _EditClientDialogState();
}

class _EditClientDialogState extends State<_EditClientDialog> {
  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController receiptNameController;
  late final TextEditingController deptController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.client.title);
    phoneController = TextEditingController(text: widget.client.phone ?? '');
    receiptNameController = TextEditingController(text: widget.receiptName);
    deptController = TextEditingController(text: widget.client.dept.toString());
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    receiptNameController.dispose();
    deptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return AlertDialog(
      title: Text(
        'تعديل الزبون',
        style: TextStyle(color: colorScheme.onSurface),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'اسم الزبون (للواجهة)'),
                validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(labelText: 'رقم الهاتف'),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: receiptNameController,
                      decoration: InputDecoration(labelText: 'اسم الفاتورة'),
                      validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.copy),
                    tooltip: 'نسخ اسم الواجهة',
                    onPressed: () {
                      receiptNameController.text = nameController.text;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: deptController,
                decoration: InputDecoration(labelText: 'الدين'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'الغاء',
            style: TextStyle(color: colorScheme.primary),
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final updatedClient = ClientModel(
                id: widget.client.id,
                title: nameController.text,
                phone: phoneController.text.isEmpty ? null : phoneController.text,
                dept: double.tryParse(deptController.text) ?? 0.0,
                editedItems: [
                  {'receiptName': receiptNameController.text}
                ],
              );
              
              try {
                await ClientsRemoteDataSourceImpl().updateClient(updatedClient);
                widget.parentContext.read<ClientsBloc>().add(LoadClients());
                Navigator.of(context).pop();
                
                if (widget.parentContext.mounted) {
                  ScaffoldMessenger.of(widget.parentContext).showSnackBar(
                    SnackBar(
                      content: Text('تم تحديث الزبون بنجاح'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (widget.parentContext.mounted) {
                  ScaffoldMessenger.of(widget.parentContext).showSnackBar(
                    SnackBar(
                      content: Text('خطأ في تحديث الزبون: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            }
          },
          child: Text('حفظ التغييرات'),
        ),
      ],
    );
  }
} 