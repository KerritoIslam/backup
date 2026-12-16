import 'package:cashier/base/pages/models.dart';
import 'package:cashier/services/auth.dart';
import 'package:cashier/services/clientdatabase.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class Loading extends StatefulWidget {
  final AppUser user;
  const Loading({super.key, required this.user});

  @override
  State<Loading> createState() => _LoadingState();
}

QuerySnapshot? documents;
QuerySnapshot? clientsDocuments;
AppUser? user;

Future fetchClients() async {
  final data = await ClientDataBaseService().clientCollection.get();

  clientsDocuments = data;
}

Future fetchroles(String uid) async {
  DocumentSnapshot? data;
  data = await AuthService().rolesCollection.doc(uid).get();
  user = AppUser(
      uid: uid,
      role: data['role'],
      name: data['Title'],
      date: data['role'] == 'admin' ? null : data['date'],
      totalIncome: data['role'] == 'admin' ? null : data['totalIncome']);
}

Future fetchdata() async {
  final data = await DatabaseService().itemCollection.get();
  documents = data;
}

class _LoadingState extends State<Loading> {
  Future<void> getData() async {
    await fetchdata();
    await fetchClients();
    await fetchroles(widget.user.uid);
    Navigator.of(context).pushReplacementNamed('/home', arguments: {
      'items': documents,
      'clients': clientsDocuments,
      'user': user
    });
  }

  @override
  void initState() {
    super.initState();
    getData();
    
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      body: Center(
        child: LoadingAnimationWidget.discreteCircle(
          color: Colors.white,
          size: 50,
        ),
      ),
    );
  }
}
