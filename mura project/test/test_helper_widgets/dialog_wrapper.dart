import 'package:flutter/material.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';

class TestDialogWrapper extends StatelessWidget {
  const TestDialogWrapper({
    super.key,
    required this.dialog,
    required this.buttonText
  });

  final dynamic dialog;
  final String buttonText;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Builder(
        builder: (BuildContext context) {
          return ElevatedButton(
            onPressed: () => AppDialog.baseDialog(
              context,
              contentBox: dialog
            ),
            child: Text(buttonText),
          );
        },
      )
    );
  }
}