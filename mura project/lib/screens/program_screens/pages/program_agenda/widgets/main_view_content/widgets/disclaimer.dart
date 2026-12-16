import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';

class Disclaimer extends StatelessWidget {
  const Disclaimer({super.key, required this.program});

  final Program program;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TappableText(
          text: AppLanguage.disclaimer,
          fontWeight: FontWeight.bold,
          onTap: () => AppDialog.disclaimerPU(context, program.disclaimer!)
        )
      ]
    );
  }
}