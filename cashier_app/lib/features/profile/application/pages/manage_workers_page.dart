import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cashier/core/models/app_user.dart';
import '../bloc/manage_workers_cubit.dart';

class ManageWorkersPage extends StatelessWidget {
  final AppUser user;
  const ManageWorkersPage({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ManageWorkersCubit(
        currentUserId: user.uid,
        currentUserRole: user.role ?? '',
      )
        ..fetchSentInvitations()
        ..fetchReceivedInvitations(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة العمال'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildManageWorkersSection(context),
              if (user.role == 'worker') ...[
                const SizedBox(height: 24),
                _buildIncomingInvitationsSection(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManageWorkersSection(BuildContext context) {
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
                ...state.sentInvitations.map((inv) => ListTile(
                      leading: const Icon(Icons.mail_outline),
                      title: Text('إلى: ${inv['workerName'] ?? ''}'),
                      subtitle: Text('الحالة: ' + _invitationStatusText(inv['status'] as String? ?? '')),
                      trailing: _invitationStatusTag(inv['status'] as String? ?? ''),
                    )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildIncomingInvitationsSection(BuildContext context) {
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
                ...state.receivedInvitations.map((inv) => ListTile(
                      leading: const Icon(Icons.mail),
                      title: Text('من: ${inv['adminName'] ?? ''}'),
                      subtitle: Text('الحالة: ' + _invitationStatusText(inv['status'] as String? ?? '')),
                      trailing: (inv['status'] as String? ?? '') == 'pending'
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.check, color: Colors.green),
                                  onPressed: () => context.read<ManageWorkersCubit>().acceptInvitation(inv['id'] as String),
                                  tooltip: 'قبول',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, color: Colors.red),
                                  onPressed: () => context.read<ManageWorkersCubit>().rejectInvitation(inv['id'] as String),
                                  tooltip: 'رفض',
                                ),
                              ],
                            )
                          : _invitationStatusTag(inv['status'] as String? ?? ''),
                    )),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _invitationStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'بانتظار القبول';
      case 'accepted':
        return 'تم القبول';
      case 'rejected':
        return 'مرفوضة';
      default:
        return status;
    }
  }

  static Widget _invitationStatusTag(String status) {
    Color color;
    String text;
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
      default:
        color = Colors.grey;
        text = status;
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
} 