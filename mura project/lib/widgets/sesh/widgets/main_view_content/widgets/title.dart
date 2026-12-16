import 'package:flutter/material.dart';
import 'package:mura/widgets/text_display.dart';

class SeshTitle extends StatelessWidget {
  const SeshTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return TextDisplay(
      text: title,
      fontSize: FontSize.cardTitle,
      fontWeight: FontWeight.w600,
      overflow: TextOverflow.ellipsis
  );
  }
}