import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/services/worker_migration_service.dart';

class WorkerMigrationPage extends StatefulWidget {
  final AppUser user;
  const WorkerMigrationPage({Key? key, required this.user}) : super(key: key);

  @override
  State<WorkerMigrationPage> createState() => _WorkerMigrationPageState();
}

class _WorkerMigrationPageState extends State<WorkerMigrationPage> {
  bool loading = false;
  Map<String, dynamic>? migrationStatus;

  @override
  void initState() {
    super.initState();
    _loadMigrationStatus();
  }

  Future<void> _loadMigrationStatus() async {
    setState(() => loading = true);
    try {
      final status = await WorkerMigrationService.getMigrationStatus();
      setState(() {
        migrationStatus = status;
        loading = false;
      });
    } catch (e) {
      setState(() {
        migrationStatus = {'error': e.toString()};
        loading = false;
      });
    }
  }

  Future<void> _runMigration() async {
    setState(() => loading = true);
    try {
      await WorkerMigrationService.runMigrationIfNeeded();
      await _loadMigrationStatus();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Migration completed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Migration failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
    setState(() => loading = false);
  }

  Future<void> _cleanupMigration() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تنظيف البيانات المهاجرة'),
        content: const Text('هل أنت متأكد من حذف جميع البيانات المهاجرة؟ هذا الإجراء لا يمكن التراجع عنه.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => loading = true);
      try {
        await WorkerMigrationService.cleanupMigratedData();
        await _loadMigrationStatus();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم تنظيف البيانات بنجاح'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('فشل في تنظيف البيانات: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ترحيل نظام العمال'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'حالة الترحيل',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          const SizedBox(height: 16),
                          if (migrationStatus != null) ...[
                            _buildStatusItem('مكتمل', migrationStatus!['isCompleted'] == true ? 'نعم' : 'لا'),
                            if (migrationStatus!['completedAt'] != null)
                              _buildStatusItem('تاريخ الإكمال', _formatTimestamp(migrationStatus!['completedAt'])),
                            _buildStatusItem('عدد الدعوات', (migrationStatus!['invitationsCount'] as int?)?.toString() ?? '0'),
                            _buildStatusItem('عدد العلاقات', (migrationStatus!['relationshipsCount'] as int?)?.toString() ?? '0'),
                            if (migrationStatus!['error'] != null)
                              _buildStatusItem('خطأ', migrationStatus!['error'] as String, isError: true),
                          ] else
                            const Text('جاري تحميل الحالة...'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'إجراءات الترحيل',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'هذا الترحيل سينشئ دعوات مقبولة لجميع العمال الحاليين لجميع المدراء. '
                            'هذا يحاكي السلوك القديم حيث كان جميع العمال مرئيين لجميع المدراء.',
                            style: TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text('تشغيل الترحيل'),
                                  onPressed: migrationStatus?['isCompleted'] == true ? null : _runMigration,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.delete),
                                  label: const Text('تنظيف البيانات'),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                  onPressed: migrationStatus?['isCompleted'] == true ? _cleanupMigration : null,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusItem(String label, String value, {bool isError = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isError ? Colors.red : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
          '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
    return timestamp.toString();
  }
} 