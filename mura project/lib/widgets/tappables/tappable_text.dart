import 'package:flutter/cupertino.dart';
import '../text_display.dart';

class TappableText extends StatelessWidget {
  const TappableText( 
      {super.key,
      required this.text,
      this.fontFamily = FontFamily.primary,
      this.textAlign = TextAlign.start,
      this.fontWeight = FontWeight.normal,
      this.fontSize = FontSize.normal,
      this.fontCase = FontCase.indifferent,
      this.fontColor = FontColor.primary,
      this.overflow = TextOverflow.fade,
      this.onTap,
      this.softWrap = false,
      this.decoration});
  final String text;
  final FontFamily? fontFamily;
  final TextAlign? textAlign;
  final FontWeight? fontWeight;
  final FontSize? fontSize;
  final FontCase? fontCase;
  final FontColor? fontColor;
  final VoidCallback? onTap;
  final TextOverflow? overflow;
  final bool? softWrap;
  final TextDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: TextDisplay(
        text: text,
        fontFamily: fontFamily,
        textAlign: textAlign,
        fontWeight: fontWeight,
        fontSize: fontSize,
        fontCase: fontCase,
        fontColor: fontColor,
        overflow: overflow,
        softWrap: softWrap,
        decoration: decoration,
      ),
    );
  }
}
