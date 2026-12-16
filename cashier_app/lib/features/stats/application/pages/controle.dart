import 'package:flutter/material.dart';
import 'package:cashier/features/profile/application/pages/manage_workers_page.dart';
import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/services/worker_earnings_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Controle extends StatefulWidget {
  const Controle({super.key});

  @override
  State<Controle> createState() => _ControleState();
}

class _ControleState extends State<Controle> {
  List<Map<String, dynamic>> workersWithEarnings = [];
  bool loading = true;
  bool _hasLoaded = false; // Add flag to prevent multiple loads

  @override
  void initState() {
    super.initState();
    // Remove the _loadWorkersWithEarnings call from here
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load workers here instead of initState
    if (!_hasLoaded) {
      _loadWorkersWithEarnings();
      _hasLoaded = true;
    }
  }

  Future<void> _loadWorkersWithEarnings() async {
    setState(() {
      loading = true;
    });

    try {
      // Get current user ID to exclude from the list and use as admin ID
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final currentUser = args?['user'] as AppUser?;
      final currentUserId = currentUser?.uid;
      
      print('=== DEBUG START ===');
      print('DEBUG: Current user details:');
      print('  - Name: ${currentUser?.name}');
      print('  - UID: $currentUserId');
      print('  - Role: ${currentUser?.role}');
      print('  - UID type: ${currentUserId.runtimeType}');
      print('  - UID value: "$currentUserId"');
      
      final workers = await WorkerEarningsService.getAllWorkersWithEarnings(
        excludeUserId: currentUserId as String?,
        adminUserId: currentUserId as String?, // Only show workers who accepted invitations from this admin
      );
      
      print('DEBUG: Found ${workers.length} workers from service');
      print('DEBUG: Raw workers data:');
      for (int i = 0; i < workers.length; i++) {
        final worker = workers[i];
        print('  Worker $i:');
        print('    - UID: "${worker['uid']}" (type: ${worker['uid'].runtimeType})');
        print('    - Name: "${worker['name']}"');
        print('    - Role: "${worker['role']}"');
        print('    - Earnings: ${worker['currentEarnings']}');
      }
      
      // Apply additional filtering to ensure current user is excluded
      final filteredWorkers = workers.where((worker) {
        final workerUid = worker['uid'] as String?;
        final workerName = worker['name'] as String?;
        final workerRole = worker['role'] as String?;
        
        print('DEBUG: Checking worker: $workerName (UID: $workerUid, Role: $workerRole)');
        print('DEBUG: Comparing with current user: $currentUserId');
        print('DEBUG: UID comparison: "${workerUid}" == "$currentUserId" = ${workerUid == currentUserId}');
        print('DEBUG: Role comparison: "$workerRole" == "admin" = ${workerRole == 'admin'}');
        print('DEBUG: Name comparison: "$workerName" == "${currentUser?.name}" = ${workerName == currentUser?.name}');
        
        // Exclude if it's the current user OR if it's an admin
        // Also exclude by name as an additional safety check
        final shouldExclude = workerUid == currentUserId || 
                             workerRole == 'admin' || 
                             workerName == currentUser?.name;
        
        if (shouldExclude) {
          print('DEBUG: ❌ EXCLUDING worker: $workerName (UID: $workerUid)');
          print('DEBUG:   Reason: UID match=${workerUid == currentUserId}, Role admin=${workerRole == 'admin'}, Name match=${workerName == currentUser?.name}');
        } else {
          print('DEBUG: ✅ INCLUDING worker: $workerName (UID: $workerUid)');
        }
        
        return !shouldExclude;
      }).toList();
      
      print('DEBUG: After filtering: ${filteredWorkers.length} workers');
      print('DEBUG: Final workers list:');
      for (final worker in filteredWorkers) {
        print('  - ${worker['name']} (${worker['uid']})');
      }
      print('=== DEBUG END ===');
      
      setState(() {
        workersWithEarnings = filteredWorkers;
        loading = false;
      });
    } catch (e) {
      print('Error loading workers: $e');
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> _resetWorkerEarnings(String workerId, String workerName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة تعيين الأرباح'),
        content: Text('هل أنت متأكد من إعادة تعيين أرباح العامل "$workerName" إلى 0؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('إعادة تعيين', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await WorkerEarningsService.resetWorkerEarnings(workerId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم إعادة تعيين أرباح العامل "$workerName"'),
            backgroundColor: Colors.green,
          ),
        );
        _loadWorkersWithEarnings(); // Reload the data
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في إعادة تعيين الأرباح: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'لم يتم إعادة التعيين بعد';
    
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
    }
    
    return 'تاريخ غير صحيح';
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final AppUser user = args?['user'] as AppUser? ??
        const AppUser(uid: 'admin123', name: 'Admin', role: 'admin');
    
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('التحكم'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadWorkersWithEarnings,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // Workers Earnings Section
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.attach_money, color: colorScheme.primary),
                              const SizedBox(width: 8),
                              const Text(
                                'أرباح العمال',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (workersWithEarnings.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'لا يوجد عمال حالياً',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            )
                          else
                            ...workersWithEarnings.map((worker) {
                              final currentEarnings = (worker['currentEarnings'] as num?)?.toDouble() ?? 0.0;
                              final lastResetAmount = (worker['lastResetAmount'] as num?)?.toDouble() ?? 0.0;
                              final lastResetDate = worker['lastResetDate'];
                              
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: colorScheme.primary,
                                            child: Text(
                                              ((worker['name'] as String?) ?? '').isNotEmpty 
                                                  ? ((worker['name'] as String?) ?? '')[0].toUpperCase()
                                                  : 'ع',
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  worker['name'] as String? ?? 'غير معروف',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                Text(
                                                  'العامل',
                                                  style: TextStyle(
                                                    color: colorScheme.onSurfaceVariant,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                '${currentEarnings.toStringAsFixed(2)} دج',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: colorScheme.primary,
                                                ),
                                              ),
                                              Text(
                                                'الأرباح الحالية',
                                                style: TextStyle(
                                                  color: colorScheme.onSurfaceVariant,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'آخر إعادة تعيين:',
                                                  style: TextStyle(
                                                    color: colorScheme.onSurfaceVariant,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                Text(
                                                  _formatDate(lastResetDate),
                                                  style: const TextStyle(fontSize: 14),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (lastResetAmount > 0)
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'المبلغ السابق:',
                                                    style: TextStyle(
                                                      color: colorScheme.onSurfaceVariant,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${lastResetAmount.toStringAsFixed(2)} دج',
                                                    style: const TextStyle(fontSize: 14),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              icon: const Icon(Icons.refresh),
                                              label: const Text('إعادة تعيين الأرباح'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red,
                                                foregroundColor: Colors.white,
                                              ),
                                              onPressed: () => _resetWorkerEarnings(
                                                (worker['uid'] as String?) ?? '',
                                                (worker['name'] as String?) ?? 'غير معروف',
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Manage Workers Section
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.group, color: colorScheme.primary),
                              const SizedBox(width: 8),
                              const Text(
                                'إدارة العمال',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text('يمكنك إدارة فريق العمل ودعوة العمال الجدد من هنا.'),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.group_add),
                            label: const Text('الانتقال إلى إدارة العمال'),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ManageWorkersPage(user: user),
                                ),
                              );
                            },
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
} 