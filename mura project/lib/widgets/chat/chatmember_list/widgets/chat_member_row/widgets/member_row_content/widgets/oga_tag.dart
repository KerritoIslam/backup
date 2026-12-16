import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class ChatMemberOgaTag extends StatelessWidget {
  const ChatMemberOgaTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: Dimensions.NORMAL_MARGIN * 0.8, vertical: Dimensions.THIN_MARGIN),
      decoration: BoxDecoration(
          border: Border.all(
            width: 2,
            color: AppColors.white,
          ),
          borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
          color: AppColors.sgTagCardColor),
      child: TextDisplay(
          text: AppLanguage.oga.toUpperCase(),
          fontWeight: FontWeight.bold,
          fontSize: FontSize.normalPlus),
    );
  }
}
