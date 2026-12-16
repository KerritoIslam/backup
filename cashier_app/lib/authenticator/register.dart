import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/services/auth.dart';
import 'package:cashier/services/rolesdatabase.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class Register extends StatefulWidget {
  final Function toggleView;
  const Register({super.key, required this.toggleView});

  @override
  State<Register> createState() => _RegisterState();
}

String error = '';

class _RegisterState extends State<Register> {
  @override
  void initState() {
    super.initState();
    error = '';
  }

  @override
  Widget build(BuildContext context) {
    TextEditingController email = TextEditingController();
    TextEditingController password = TextEditingController();
    TextEditingController confirmPassword = TextEditingController();

    return Scaffold(
        body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Register'),
            const SizedBox(height: 20),
            TextField(
              controller: email,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'email',
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Password',
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              obscureText: true,
              controller: confirmPassword,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Confirm Password',
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (password.text == confirmPassword.text) {
                  AppUser? result = await AuthService()
                      .registerWithEmailAndPassword(email.text, password.text);
                  if (result == null) {
                    setState(() {
                      error = 'Please supply a valid email';
                    });
                  } else {
                    Rolesdatabase(roleID: result.uid)
                        .updateRole(title: result.name ?? '', role: 'worker');
                  }
                } else {
                  setState(() {
                    error = 'Passwords do not match';
                  });
                }
              },
              child: const Text('Register'),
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
                Text('Already have an account?'),
                const SizedBox(width: 10),
                TextButton(
                  onPressed: () {
                    widget.toggleView();
                  },
                  child: const Text(
                    'Singin',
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
