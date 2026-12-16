import 'package:cashier/base/pages/additem.dart';
import 'package:cashier/base/pages/controle/controle.dart';
import 'package:cashier/base/pages/home.dart';
import 'package:cashier/base/pages/income.dart';
import 'package:cashier/base/pages/loading.dart';
import 'package:cashier/base/pages/models.dart';
import 'package:cashier/base/pages/outcome/clients.dart';
import 'package:cashier/base/pages/outcome/outcome.dart';
import 'package:cashier/base/pages/outcome/pricing.dart';
import 'package:cashier/base/pages/outcome/print.dart';
import 'package:cashier/base/pages/states/history.dart';
import 'package:cashier/base/pages/states/otherhistory.dart';
import 'package:cashier/base/pages/states/personalhistory.dart';
import 'package:cashier/base/pages/states/states.dart';
import 'package:cashier/base/pages/stock.dart';
import 'package:flutter/material.dart';

import 'pages/outcome/picking.dart';

class MyApp extends StatefulWidget {
  final AppUser user;
  const MyApp({super.key, required this.user});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cashier',
      initialRoute: '/',
      routes: {
        '/home': (context) => const Home(),
        '/': (context) => Loading(user: widget.user),
        '/income': (context) => const Income(),
        '/stock': (context) => const Stock(),
        '/stock/additem': (context) => const AddItems(),
        '/clients/outcome': (context) => const Outcome(),
        '/print': (context) => const Printing(),
        '/picking': (context) => const Picking(),
        '/clients/pricing': (context) => const Pricing(),
        '/clients': (context) => const Clients(),
        '/stats': (context) => Stats(
              userID: widget.user.uid,
            ),
        '/stats/otherhistory': (context) {
          final user = ModalRoute.of(context)!.settings.arguments as AppUser;
          return OtherHistory(user: user);
        },
        '/stats/history': (context) => const History(),
        '/stats/personalhistory': (context) =>
            PersonalHistory(user: widget.user),
        '/stats/controle': (context) => const Controle(),
      },
    );
  }
}
