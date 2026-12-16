import 'package:flutter/material.dart';
import 'package:mura/widgets/text_display.dart';

class InfoKey extends StatelessWidget {
  const InfoKey(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return TextDisplay(
      text: "$text:",
      fontColor: FontColor.darkest,
      fontWeight: FontWeight.bold,
      fontSize: FontSize.large,
    );
  }
}