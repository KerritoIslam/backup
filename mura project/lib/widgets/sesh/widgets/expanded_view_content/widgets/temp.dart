import 'package:flutter/material.dart';
import 'package:mura/widgets/text_display.dart';

class Temp extends StatelessWidget {
  const Temp({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextDisplay(
        text: text, 
        fontSize: FontSize.xxlarge, 
        fontWeight: FontWeight.bold, 
        fontColor: FontColor.white
      )
    );
  }
}