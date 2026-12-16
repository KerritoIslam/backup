import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/bubble_tag.dart';
import 'package:mura/widgets/text_display.dart';

class WrappedBubbleTags extends StatelessWidget {
  const WrappedBubbleTags({super.key, 
  required this.list,
  required this.isFocus,
  this.isAgenda = false,
});

  final List<String> list;
  final bool isFocus;
  final bool isAgenda;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        alignment: WrapAlignment.start,
        runAlignment: WrapAlignment.start,
        runSpacing: Dimensions.SLIM_MARGIN,
        crossAxisAlignment: WrapCrossAlignment.center,
        verticalDirection: VerticalDirection.down,
        children: [
          TextDisplay(
            text: "${isFocus ? AppLanguage.focus : AppLanguage.pluses}: ",
            fontColor: isAgenda ? FontColor.deepBlue : FontColor.programCategory,
            fontWeight: FontWeight.bold,
            fontSize: FontSize.large
          ),
          ...List<Widget>.generate(
                  list.length,
                  (index) => Padding(
                      padding: EdgeInsets.only(right: Dimensions.SLIM_MARGIN),
                      child: BubbleTag(
                        text: list[index],
                        isFE: !isFocus && list[index] == AppLanguage.firstExperience,
                        color: AppColors.sgTagCardColor,
                        useProgramTitleColor: true,
                      )))
        ]
      )
    );
  }
}