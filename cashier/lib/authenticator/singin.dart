import 'package:cashier/services/auth.dart';
import 'package:cashier/shared/sharedloading.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class Singin extends StatefulWidget {
  final Function toggleView;
  const Singin({super.key, required this.toggleView});

  @override
  State<Singin> createState() => _SinginState();
}

String error = '';
bool loading = false;

class _SinginState extends State<Singin> {
  @override
  void initState() {
    super.initState();
    loading = false;
    error = '';
  }

  @override
  Widget build(BuildContext context) {
    TextEditingController email = TextEditingController();
    TextEditingController password = TextEditingController();

    return loading
        ? SharedLoading()
        : Scaffold(
            body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Singin'),
                  const SizedBox(height: 20),
                  TextField(
                    controller: email,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Email',
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    obscureText: true,
                    controller: password,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Password',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        loading = true;
                      });
                      dynamic result = await AuthService()
                          .signInWithEmailAndPassword(
                              email.text, password.text);
                      if (result == null) {
                        setState(() {
                          loading = false;
                          error = 'Please supply a valid email';
                        });
                      }
                    },
                    child: const Text('Singin'),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    error,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Don\'t have an account?'),
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: () {
                          widget.toggleView();
                        },
                        child: const Text(
                          'Register',
                          style: TextStyle(
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ));
  }
}
