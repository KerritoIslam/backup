import 'package:cashier/base/pages/models.dart';
import 'package:cashier/services/auth.dart';
import 'package:cashier/shared/sharedloading.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Stats extends StatefulWidget {
  final String? userID;
  const Stats({super.key, this.userID});

  @override
  State<Stats> createState() => _StatsState();
}

QuerySnapshot? documents;
bool loading = false;
bool admin = false;
bool initialised = false;

class _StatsState extends State<Stats> {
  Future<void> getData() async {
    setState(() {
      loading = true;
    });

    documents = await AuthService().rolesCollection.get();
    setState(() {
      loading = false;
    });
  }

  @override
  initState() {
    super.initState();
  }

  List<AppUser> Mefirst(List<AppUser> users) {
    for (int i = 0; i < users.length; i++) {
      if (users[i].uid == widget.userID) {
        var temp = users[0];
        users[0] = users[i];
        users[i] = temp;
      }
    }
    return users;
  }

  AppUser? user;
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (!initialised) {
      getData();
      initialised = true;
    }

    List<AppUser> users = documents == null
        ? []
        : documents!.docs.map((DocumentSnapshot e) {
            if (e.id == widget.userID) {
              user = AppUser(
                  uid: e.id,
                  role: e['role'],
                  name: e['Title'],
                  date: e['role'] == 'admin' ? null : e['date'],
                  totalIncome: e['role'] == 'admin' ? null : e['totalIncome']);
            }
            return AppUser(
                uid: e.id,
                role: e['role'],
                name: e['Title'],
                date: e['role'] == 'admin' ? null : e['date'],
                totalIncome: e['role'] == 'admin' ? null : e['totalIncome']);
          }).toList();

    List<Map<String, dynamic>> Content = [];
    users = Mefirst(users);
    admin = user == null ? false : user!.role == 'admin';

    // Add admin sections
    if (admin) {
      Content.addAll([
        {
          'Title': 'التاريخ العام',
          'content': '/stats/history',
          'icon': Icons.history_rounded,
          'color': colorScheme.primary,
        },
        {
          'Title': 'التحكم',
          'content': '/stats/controle',
          'icon': Icons.settings_rounded,
          'color': colorScheme.tertiary,
        },
      ]);
    }

    // Add user sections
    Content.addAll(users.map((AppUser e) => {
          'Title': e.uid == widget.userID ? 'تاريخي' : 'تاريخ ${e.name}',
          'content': e.uid == widget.userID
              ? '/stats/personalhistory'
              : '/stats/otherhistory',
          'icon': Icons.person_rounded,
          'color': e.uid == widget.userID
              ? colorScheme.secondary
              : colorScheme.primary,
          'user': {
            'uid': e.uid,
            'role': e.role,
            'name': e.name,
            'date': e.date,
            'totalIncome': e.totalIncome,
          },
        }));

    return loading
        ? const SharedLoading()
        : Scaffold(
            appBar: AppBar(
              title: const Text('الإحصائيات'),
              centerTitle: true,
            ),
            body: RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  getData();
                });
              },
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                itemCount: Content.length,
                itemBuilder: (context, index) {
                  final item = Content[index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        if (item['content'] == '/stats/personalhistory' ||
                            item['content'] == '/stats/otherhistory') {
                          final userData = item['user'] as Map<String, dynamic>;
                          final user = AppUser(
                            uid: userData['uid'],
                            role: userData['role'],
                            name: userData['name'],
                            date: userData['date'],
                            totalIncome: userData['totalIncome'],
                          );
                          Navigator.pushNamed(context, item['content'],
                              arguments: user);
                        } else {
                          Navigator.pushNamed(context, item['content']);
                        }
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item['icon'],
                            size: 48,
                            color: item['color'],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            item['Title'],
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
  }
}
