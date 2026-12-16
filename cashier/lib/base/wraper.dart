import 'package:cashier/authenticator/autenticat.dart';
import 'package:cashier/base/pages/models.dart';
import 'package:cashier/base/rout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class Wraper extends StatefulWidget {
  const Wraper({super.key});
  @override
  State<Wraper> createState() => _WraperState();
}

class _WraperState extends State<Wraper> {
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AppUser?>(context);
    if (user == null) {
      return const Autenticat();
    }else 
      return MyApp(user: user,);
    }
    
  }

