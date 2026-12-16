import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/features/clients/data/models/client_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/manage_workers_cubit.dart';
import 'package:cashier/services/worker_management_service.dart';

class ProfilePage extends StatefulWidget {
  final AppUser user;
  const ProfilePage({Key? key, required this.user}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  double totalDebt = 0.0;
  Map<String, double> earningsPerDay = {};
  List<AppUser> workers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => loading = true);
    await Future.wait([
      _fetchTotalDebt(),
      _fetchEarningsPerDay(),
      if (widget.user.role == 'admin') _fetchMyWorkers(),
    ]);
    setState(() => loading = false);
  }

  Future<void> _fetchTotalDebt() async {
    final clientsSnap = await FirebaseFirestore.instance.collection('clients').get();
    double sum = 0.0;
    for (final doc in clientsSnap.docs) {
      final data = doc.data();
      sum += (data['Dept'] as num?)?.toDouble() ?? 0.0;
    }
    totalDebt = sum;
  }

  Future<void> _fetchEarningsPerDay() async {
    final statsDoc = await FirebaseFirestore.instance.collection('stats').doc('History').get();
    final data = statsDoc.data();
    final content = data?['Content'] as List<dynamic>?;
    final Map<String, double> earnings = {};
    if (content != null) {
      for (final record in content) {
        if (record is Map<String, dynamic> && record['operationType'] == 'sell') {
          final timestamp = record['timestamp'];
          final paid = (record['paid'] as num?)?.toDouble() ?? 0.0;
          if (timestamp is Timestamp) {
            final date = timestamp.toDate();
            final day = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
            earnings[day] = (earnings[day] ?? 0) + paid;
          }
        }
      }
    }
    earningsPerDay = earnings;
  }

  Future<void> _fetchMyWorkers() async {
    try {
      // Use the new service to get only workers who have accepted invitations
      final myWorkers = await WorkerManagementService.getMyWorkers(widget.user.uid);
      setState(() {
        workers = myWorkers;
      });
    } catch (e) {
      print('Error fetching my workers: $e');
      setState(() {
        workers = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : BlocProvider(
              create: (_) => ManageWorkersCubit(
                currentUserId: widget.user.uid,
                currentUserRole: widget.user.role ?? '',
              )
                ..fetchSentInvitations()
                ..fetchReceivedInvitations(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildUserHeader(colorScheme),
                    const SizedBox(height: 24),
                    _buildDashboardCards(colorScheme),
                    const SizedBox(height: 24),
                    _buildEarningsChart(),
                    if (widget.user.role == 'admin') ...[
                      const SizedBox(height: 24),
                      _buildWorkersList(),
                      const SizedBox(height: 24),
                      _buildManageWorkersSection(),
                    ],
                    if (widget.user.role == 'worker') ...[
                      const SizedBox(height: 24),
                      _buildIncomingInvitationsSection(),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildUserHeader(ColorScheme colorScheme) {
    return Row(
      children: [
        CircleAvatar(
          radius: 32,
          child: Icon(Icons.person, size: 40, color: colorScheme.onPrimary),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.user.name ?? 'اسم المستخدم', style: Theme.of(context).textTheme.titleLarge),
            Text('الدور: ${widget.user.role ?? 'غير محدد'}', style: TextStyle(color: colorScheme.primary)),
          ],
        ),
      ],
    );
  }

  Widget _buildDashboardCards(ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatCard('إجمالي الديون', totalDebt.toStringAsFixed(2) + ' دج', Icons.account_balance_wallet, colorScheme.error),
        _buildStatCard('عدد العمال', widget.user.role == 'admin' ? workers.length.toString() : '-', Icons.group, colorScheme.secondary),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsChart() {
    // TODO: Use a real chart package for diagrams, allow editing user info, and add more stats if needed.
    final days = earningsPerDay.keys.toList()..sort();
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('الأرباح اليومية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            if (earningsPerDay.isEmpty)
              const Text('لا توجد بيانات أرباح'),
            if (earningsPerDay.isNotEmpty)
              SizedBox(
                height: 180,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: days.length,
                  itemBuilder: (context, i) {
                    final day = days[i];
                    final value = earningsPerDay[day] ?? 0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 24,
                            height: (value / 100).clamp(10, 150), // Simple bar height
                            color: Colors.green,
                          ),
                          const SizedBox(height: 4),
                          Text(day, style: const TextStyle(fontSize: 10)),
                          Text(value.toStringAsFixed(0), style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkersList() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('قائمة العمال', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            if (workers.isEmpty)
              const Text('لا يوجد عمال'),
            if (workers.isNotEmpty)
              ...workers.map((w) => ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(w.name ?? 'اسم العامل'),
                    subtitle: Text('الدور: ${w.role ?? 'غير محدد'}'),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _buildManageWorkersSection() {
    return BlocConsumer<ManageWorkersCubit, ManageWorkersState>(
      listener: (context, state) {
        if (state.error != null && state.error!.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error!)),
          );
        }
      },
      builder: (context, state) {
        return Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('إدارة العمال', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'ابحث بالاسم أو البريد الإلكتروني...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => context.read<ManageWorkersCubit>().searchUsers(value),
                ),
                const SizedBox(height: 12),
                if (state.loading) const LinearProgressIndicator(),
                if (state.searchResults.isNotEmpty)
                  ...state.searchResults.map((user) {
                    final alreadyInvited = state.sentInvitations.any((inv) => inv['toUserId'] == user.uid && inv['status'] == 'pending');
                    return ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(user.name ?? 'اسم المستخدم'),
                      subtitle: Text('الدور: ${user.role ?? 'غير محدد'}'),
                      trailing: ElevatedButton(
                        onPressed: alreadyInvited ? null : () => context.read<ManageWorkersCubit>().sendInvitation(user),
                        child: alreadyInvited ? const Text('بانتظار القبول') : const Text('إرسال دعوة'),
                      ),
                    );
                  }),
                if (state.searchQuery.isNotEmpty && state.searchResults.isEmpty && !state.loading)
                  const Text('لا يوجد مستخدمين بهذا البحث'),
                const SizedBox(height: 16),
                const Text('الدعوات المرسلة', style: TextStyle(fontWeight: FontWeight.bold)),
                ...state.sentInvitations.map((inv) {
                  final status = inv['status'] as String? ?? '';
                  final isExpired = inv['isExpired'] as bool? ?? false;
                  final isPending = status == 'pending' && !isExpired;
                  
                  return ListTile(
                    leading: const Icon(Icons.mail_outline),
                    title: Text('إلى: ${inv['workerName'] ?? ''}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('الحالة: ' + _invitationStatusText(status, isExpired: isExpired)),
                        if (isExpired) 
                          const Text('انتهت صلاحية الدعوة', style: TextStyle(color: Colors.red, fontSize: 12)),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isPending)
                          IconButton(
                            icon: const Icon(Icons.cancel, color: Colors.orange),
                            onPressed: inv['id'] != null ? () => _cancelInvitation(context, inv['id'] as String) : null,
                            tooltip: 'إلغاء الدعوة',
                          ),
                        _invitationStatusTag(status, isExpired: isExpired),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildIncomingInvitationsSection() {
    return BlocBuilder<ManageWorkersCubit, ManageWorkersState>(
      builder: (context, state) {
        return Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الدعوات الواردة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                if (state.receivedInvitations.isEmpty)
                  const Text('لا توجد دعوات حالية'),
                ...state.receivedInvitations.map((inv) {
                  final status = inv['status'] as String? ?? '';
                  final isExpired = inv['isExpired'] as bool? ?? false;
                  final isPending = status == 'pending' && !isExpired;
                  
                  return ListTile(
                    leading: const Icon(Icons.mail),
                    title: Text('من: ${inv['adminName'] ?? ''}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('الحالة: ' + _invitationStatusText(status, isExpired: isExpired)),
                        if (isExpired) 
                          const Text('انتهت صلاحية الدعوة', style: TextStyle(color: Colors.red, fontSize: 12)),
                      ],
                    ),
                    trailing: isPending
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.check, color: Colors.green),
                                onPressed: inv['id'] != null ? () => context.read<ManageWorkersCubit>().acceptInvitation(inv['id'] as String) : null,
                                tooltip: 'قبول',
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, color: Colors.red),
                                onPressed: inv['id'] != null ? () => context.read<ManageWorkersCubit>().rejectInvitation(inv['id'] as String) : null,
                                tooltip: 'رفض',
                              ),
                            ],
                          )
                        : _invitationStatusTag(status, isExpired: isExpired),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _invitationStatusText(String status, {bool isExpired = false}) {
    if (isExpired) return 'منتهية الصلاحية';
    
    switch (status) {
      case 'pending':
        return 'بانتظار القبول';
      case 'accepted':
        return 'تم القبول';
      case 'rejected':
        return 'مرفوضة';
      case 'canceled':
        return 'ملغية';
      case 'expired':
        return 'منتهية الصلاحية';
      default:
        return status;
    }
  }

  static Widget _invitationStatusTag(String status, {bool isExpired = false}) {
    Color color;
    String text;
    
    if (isExpired) {
      color = Colors.grey;
      text = 'منتهية الصلاحية';
    } else {
      switch (status) {
        case 'pending':
          color = Colors.orange;
          text = 'بانتظار القبول';
          break;
        case 'accepted':
          color = Colors.green;
          text = 'تم القبول';
          break;
        case 'rejected':
          color = Colors.red;
          text = 'مرفوضة';
          break;
        case 'canceled':
          color = Colors.purple;
          text = 'ملغية';
          break;
        case 'expired':
          color = Colors.grey;
          text = 'منتهية الصلاحية';
          break;
        default:
          color = Colors.grey;
          text = status;
      }
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }

  void _cancelInvitation(BuildContext context, String invitationId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الدعوة'),
        content: const Text('هل أنت متأكد من إلغاء هذه الدعوة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ManageWorkersCubit>().cancelInvitation(invitationId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('إلغاء الدعوة', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
} 