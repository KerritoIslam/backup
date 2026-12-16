import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class AddNewActionStep extends StatelessWidget {
  const AddNewActionStep({
    super.key,
    required this.actionCardHeight,
    required this.onTap
  });

  final double actionCardHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TappableContainer(
      margin: EdgeInsets.only(left: Dimensions.XXLARGE_MARGIN, right: Dimensions.NORMAL_MARGIN),
      height: actionCardHeight,
      onTap: () => onTap(),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(
          Radius.circular(Dimensions.CARD_ROUNDING),
        ),
      ),
      child: Row(
        children: const [
          Space(spacing: Spacing.small),
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.tertiaryAccent,
            child: Icon(
              Icons.add,
              color: AppColors.buttonText,
              size: 15,
            ),
          ),
          Space(spacing: Spacing.small),
          Expanded(
            child: TextDisplay(
              text: AppLanguage.addActionStep,
              fontWeight: FontWeight.bold,
            ),
          )
        ],
      ),
    );
  }
}