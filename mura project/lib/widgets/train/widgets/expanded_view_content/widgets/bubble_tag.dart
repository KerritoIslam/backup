import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/popups/hold_down_info_popup.dart';
import 'package:mura/widgets/text_display.dart';

class BubbleTag extends StatelessWidget {
  const BubbleTag({super.key, required this.text, this.useTrainTitleColor = false, this.isFE = false});

  final String text;
  final bool useTrainTitleColor;
  final bool isFE;

  @override
  Widget build(BuildContext context) {
    return isFE
      ? HoldDownInfoPU(
        logoTitle: AppLanguage.sesh,
        explanation: AppLanguage.sesh,
        child: _content(),
      ) : _content();
  }

  Widget _content() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
        border: isFE ? Border.all(color: AppColors.mainAccent) : null
      ),
      child: TextDisplay(
          fontHeight: 1.3,
          text: text,
          fontWeight: FontWeight.bold,
          fontColor: useTrainTitleColor? FontColor.programTitle: FontColor.primary
      ),
    );
  }
}