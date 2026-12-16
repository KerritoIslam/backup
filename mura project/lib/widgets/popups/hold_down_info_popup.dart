import 'package:flutter/material.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/text_display.dart';
import '../../miscellaneous/constants/dimensions.dart';

class HoldDownInfoPU extends StatelessWidget {
  const HoldDownInfoPU(
      {super.key, required this.child, required this.logoTitle, required this.explanation});

  final Widget child;
  final String logoTitle;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onLongPress: () => AppDialog.titledDialog(context,
            title: logoTitle,
            content: Padding(
                padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
                child: Align(
                    alignment: Alignment.center,
                    child: TextDisplay(
                      text: explanation,
                      fontSize: FontSize.xlarge,
                      textAlign: TextAlign.center,
                      fontColor: FontColor.primary,
                    ))),
            height: _getPopUpHeight(context, explanation)),
        child: child);
  }

  DialogPopUpHeight _getPopUpHeight(BuildContext context, String explanation) {
    int textLength = explanation.length;
    if (textLength > 850) return DialogPopUpHeight.almostFull;
    if (textLength > 750) return DialogPopUpHeight.large;
    if (textLength > 650) return DialogPopUpHeight.largeMinus;
    if (textLength > 550) return DialogPopUpHeight.mediumPlus;
    if (textLength > 450) return DialogPopUpHeight.mediumMinus;
    if (textLength > 350) return DialogPopUpHeight.half;
    if (textLength > 250) return DialogPopUpHeight.halfMinus;
    if (textLength > 150) return DialogPopUpHeight.small;
    if (textLength > 75) {
      return DialogPopUpHeight.smallMinus;
    } else {
      return DialogPopUpHeight.extraSmall;
    }
  }
}
