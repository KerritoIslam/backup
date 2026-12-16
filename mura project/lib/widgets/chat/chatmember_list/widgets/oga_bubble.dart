import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/text_display.dart';

class OgaBubble extends StatelessWidget {
  const OgaBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return TextDisplay(text: " (${AppLanguage.oga})");
  }
}
