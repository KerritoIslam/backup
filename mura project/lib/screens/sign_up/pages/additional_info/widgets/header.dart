import 'package:flutter/material.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class Header extends StatelessWidget {
  Header({Key? key, required this.text, this.topPadding = true, this.textAlign = TextAlign.center, this.bottomSpace = true}) : super(key: key);

  String text;
  bool topPadding;
  TextAlign textAlign;
  bool bottomSpace;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (topPadding) Space(spacing: Spacing.large,),
        TextDisplay(text: text, textAlign: textAlign, fontWeight: FontWeight.bold, fontSize: FontSize.xlarge,),
        if (bottomSpace) Space(),
      ],
    );
  }
}