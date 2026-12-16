import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/extensions/border.dart';

class DaysOfTheWeekChooser extends StatelessWidget {
  const DaysOfTheWeekChooser({
    super.key,
    required this.onTap,
    required this.days,
    this.padding,
    this.selectableDays
  });

  final Function(int) onTap;
  final List<int> days;
  final EdgeInsets? padding;
  final List<int>? selectableDays;

  @override
  Widget build(BuildContext context) {
    List<int> daysToDisplay = List.generate(7, (index) => index);
    if (selectableDays != null) {
      selectableDays!.sort();
      daysToDisplay = selectableDays!;
    }
    return Wrap(
      runSpacing: 5,
      alignment: WrapAlignment.center ,
      children: daysToDisplay.map((day){
        return GestureDetector(
          onTap: () => onTap(day),
          child: Padding(
            padding: padding ?? EdgeInsets.symmetric(horizontal: Dimensions.SMALL_SPACE),
            child: 
            _bubbleTag(
              context,
              AppLanguage.daysOfTheWeekShort[day],
              days.contains(day)
            ),
          )
        );
      }).toList() ,
    );
  }

  Widget _bubbleTag(BuildContext context, String text, bool isSelected){
    return Container(
      height: MediaQuery.of(context).size.height * .043,
      width: 60,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
      decoration: BoxDecoration(
          color: !isSelected? AppColors.transparent: AppColors.mainAccent,
          borderRadius: BorderRadiusExtension.thickBorderRadius,
          border: Border.all(
            color: isSelected ? AppColors.mainAccent : AppColors.thickWhiteBorder,
            width: AppConstants.thickWhiteBorderWidth
          ),
      ),
      child: TextDisplay(
          fontSize: FontSize.normalPlus,
          text: text,
          fontWeight: FontWeight.bold,
          fontColor: isSelected? FontColor.white : FontColor.deepBlue
      ),
    );
  }
}