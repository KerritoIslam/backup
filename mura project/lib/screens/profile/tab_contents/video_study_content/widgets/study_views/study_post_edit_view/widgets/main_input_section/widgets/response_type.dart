import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class StudyEditViewResponseTypeSelection extends StatelessWidget {
  const StudyEditViewResponseTypeSelection({super.key, required this.isOpen, required this.onTap});

  final bool? isOpen;
  final Function(bool) onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
            flex: 3,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
              child: Row(children: [
                Expanded(
                    child: _responseTypeCard(
                        title: AppLanguage.open,
                        description: AppLanguage.openResponseTypeDescription)),
                Space(),
                Expanded(
                    child: _responseTypeCard(
                        title: AppLanguage.proResponse,
                        description: AppLanguage.proResponseTypeDescription))
              ]),
            )),
        Expanded(
            child: TextDisplay(
          text: AppLanguage.responseTypeMessageBelow,
          textAlign: TextAlign.center,
          // fontSize: FontSize.small,
        ))
      ],
    );
  }

  Widget _responseTypeCard({required String title, required String description}) {
    return InkWell(
      onTap: () => onTap(title == AppLanguage.open),
      child: Container(
        decoration: BoxDecoration(
          color: _color(title),
          border: Border.all(width: AppConstants.thickWhiteBorderWidth, color: AppColors.white),
          borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING)
        ),
        height: double.infinity,
        child: Column(
          children: [
            TextDisplay(
              text: title,
              textAlign: TextAlign.center,
              fontWeight: FontWeight.bold,
              fontColor: _fontColor(title),
            ),
            Flexible(
              child: TextDisplay(
                text: description,
                textAlign: TextAlign.center,
                fontColor: _fontColor(title),
              ),
            )
          ],
        ),
      ),
    );
  }

  Color? _color(String title) {
    if (isOpen != null && (isOpen! && title == AppLanguage.open 
      || !isOpen! && title != AppLanguage.open)) {
      return AppColors.white;
    } else {
      return null;
    }
  }

  FontColor? _fontColor(String title) {
    if (isOpen != null && (isOpen! && title == AppLanguage.open || !isOpen! && title != AppLanguage.open)) {
      return FontColor.primary;
    } else {
      return FontColor.white;
    }
  }
}
