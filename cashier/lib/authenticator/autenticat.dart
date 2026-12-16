import 'package:flutter/material.dart';
import 'package:cashier/authenticator/register.dart';
import 'package:cashier/authenticator/singin.dart';
import 'package:flutter/widgets.dart';

class Autenticat extends StatefulWidget {
  const Autenticat({super.key});

  @override
  State<Autenticat> createState() => _AutenticatState();
}

class _AutenticatState extends State<Autenticat> {
  bool showSingin = true;
  @override
  Widget build(BuildContext context) {
    void toggleView() {
      setState(() => showSingin = !showSingin);
    }

    if (showSingin) {
      return MaterialApp(
          home: Singin(
        toggleView: toggleView,
      ));
    } else {
      return MaterialApp(
          home: Register(
        toggleView: toggleView,
      ));
    }
  }
}
