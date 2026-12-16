import 'package:cashier/base/pages/models.dart';
import 'package:cashier/services/auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Controle extends StatefulWidget {
  const Controle({super.key});

  @override
  State<Controle> createState() => _ControleState();
}

class _ControleState extends State<Controle> {
  @override
  Widget build(BuildContext context) {
    List<AppUser> users =
        ModalRoute.of(context)!.settings.arguments as List<AppUser>;

    List<AppUser> workerUsers =
        users.where((AppUser user) => user.role == 'worker').toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle'),
        backgroundColor: Colors.indigo[900],
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
          itemCount: workerUsers.length,
          itemBuilder: (BuildContext context, int index) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
              child: Column(
                children: [
                  ListTile(
                      trailing:
                          Text((workerUsers[index].totalIncome).toString()),
                      title: Text(workerUsers[index].name!),
                      leading: IconButton(
                          onPressed: () {
                            AuthService().updateUserData(
                                uid: workerUsers[index].uid,
                                role: 'worker',
                                name: workerUsers[index].name!,
                                date: Timestamp.now(),
                                totalincome: 0);
                            setState(() {
                              workerUsers[index].totalIncome = 0;
                            });
                          },
                          icon: Icon(Icons.refresh)),
                      onTap: () {
                        Navigator.pushNamed(context, '/stats/personalhistory',
                            arguments: workerUsers[index]);
                      },
                      textColor: Colors.white,
                      tileColor: Colors.indigo,
                      iconColor: const Color.fromARGB(255, 174, 179, 221),
                      focusColor: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      )),
                  Row(
                    children: [
                      Expanded(
                          child: Divider(
                        color: Colors.black,
                        thickness: 1,
                        height: 10,
                        indent: 10,
                        endIndent: 10,
                      )),
                      Text(workerUsers[index]
                          .date!
                          .toDate()
                          .toString()
                          .substring(0, 10)),
                      Expanded(
                          child: Divider(
                        color: Colors.black,
                        thickness: 1,
                        height: 10,
                        indent: 10,
                        endIndent: 10,
                      ))
                    ],
                  )
                ],
              ),
            );
          }),
    );
  }
}
