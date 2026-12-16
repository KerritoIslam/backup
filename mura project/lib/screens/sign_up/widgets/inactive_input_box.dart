import 'package:flutter/material.dart';
import 'package:mura/widgets/text_display.dart';

class InactiveInputBox extends StatelessWidget {
  const InactiveInputBox({super.key, 
  required this.text,
  this.decoration
  });

  final String text;
  final Decoration? decoration;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: decoration,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 9.1, bottom: 2.5),
          child: TextDisplay(
            fontSize: FontSize.normal,
            fontColor: FontColor.opacityFeintText,
            text: text,
            maxLines: 1,
          ),
        ),
      ),
    );
  }
}
