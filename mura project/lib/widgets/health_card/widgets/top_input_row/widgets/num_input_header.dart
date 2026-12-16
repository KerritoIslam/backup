import 'package:flutter/material.dart';
import 'package:mura/widgets/text_display.dart';

class HealthCardNumberInputHeader extends StatelessWidget {
  const HealthCardNumberInputHeader({
    super.key,
    required this.title,
    required this.text
  });

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return TextDisplay(
      text: title,
      fontSize: FontSize.small,
      fontColor: text.isNotEmpty ? FontColor.black : FontColor.white,
    );
  }
}