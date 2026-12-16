import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/space.dart';
import 'package:flutter/material.dart';

class SignupTemplate extends StatelessWidget{
  SignupTemplate({required this.title, required this.content, this.showTitle = true});

  String title;
  List<Widget> content;
  bool showTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          if (showTitle) ...[
          TextDisplay(
            text: this.title,
            textAlign: TextAlign.center,
            fontSize: FontSize.cardTitle,
            fontWeight: FontWeight.bold,
          ),
          Space(spacing: Spacing.normal,),],
          ...content
        ]
    );
  }
}