import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class BubbleTag extends StatelessWidget {
  const BubbleTag({
    super.key,
    this.text,
    this.useProgramTitleColor = false,
    this.isFE = false,
    this.verticalPadding,
    this.horizontalPadding,
    this.color = AppColors.white,
    this.stringWidget,
    this.height,
    this.width,
    this.fillFullWidth = false,
    this.useWrap = true,
    this.dropShadowColor,
    this.border,
    this.fontSize = FontSize.normal,
    this.fontHeight = 1.3,
    this.fontColor,
    this.borderRadius,
    this.isAgenda = false
  });

  final String? text;
  final bool useProgramTitleColor;
  final bool isFE;
  final double? verticalPadding;
  final double? horizontalPadding;
  final Color? color;
  final Widget? stringWidget;
  final double? height;
  final double? width;
  final bool fillFullWidth;
  final bool useWrap;
  final Color? dropShadowColor;
  final Border? border;
  final FontSize? fontSize;
  final double? fontHeight;
  final FontColor? fontColor;
  final BorderRadius? borderRadius;
  final bool isAgenda;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding ?? 5, vertical: verticalPadding ?? 0),
      height: height,
      width: width ?? (fillFullWidth ? double.infinity : null),
      decoration: BoxDecoration(
        color: isFE? AppColors.deepBlue : color,
        borderRadius: borderRadius ?? BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
        border: border ?? (isFE ? Border.all(color: AppColors.white) : null),
        boxShadow: dropShadowColor != null ? [
          BoxShadow(
            color: dropShadowColor!,
            spreadRadius: 1,
            blurRadius: 1,
            offset: Offset(1, 1), // changes position of shadow
          ),
        ] : null,
      ),
      child: useWrap 
        ? Wrap(children: [_content])
        : Center(child: _content)
    );
  }

  Widget get _content {
    if (text != null) {
      return TextDisplay(
        fontHeight: fontHeight,
        text: text!,
        fontWeight: FontWeight.bold,
        fontColor: fontColor ?? (isFE ? FontColor.white : (useProgramTitleColor? (isAgenda ? FontColor.deepBlue : FontColor.programTitle): FontColor.primary)),
        fontSize: fontSize,
        textAlign: TextAlign.center,
      );
    } else {
      return stringWidget!;
    }
  }
}