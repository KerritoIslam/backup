import 'package:flutter/material.dart';
import 'package:mura/extensions/text_styling.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class DialogDaysOfTheWeekChooser extends StatelessWidget {
  const DialogDaysOfTheWeekChooser({
    super.key,
    required this.onTap,
    required this.days,
    this.padding,
    this.selectableDays,
    this.activeDay,
    this.disabled = false,
  });
  
  final Function(int) onTap;
  final List<int> days;
  final EdgeInsets? padding;
  final List<int>? selectableDays;
  final int? activeDay;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    List<int> daysToDisplay = List.generate(7, (index) => index);
    if (selectableDays != null) {
      selectableDays!.sort();
      daysToDisplay = selectableDays!;
    }
    return SizedBox(
      width: MediaQuery.of(context).size.width*0.81,
      child: Row(
        children: daysToDisplay
            .map((day) => Expanded(
              child: GestureDetector(
                    onTap: disabled ? () {} : () => onTap(day),
                    child: Opacity(
                      opacity: disabled ? AppConstants.disabledOpacity : 1,
                      child: Padding(
                        padding: padding ??
                            EdgeInsets.symmetric(
                              horizontal: Dimensions.SMALL_SPACE,
                            ),
                        child: _bubbleTag(context,
                            text: AppLanguage.daysOfTheWeekSingleLetter[day],
                            isSelected: days.contains(day),
                            isActive: activeDay == day
                        ),
                      ),
                    ),
                  ),
              )
            ).toList(),
      ),
    );
  }

  _bubbleTag(BuildContext context, {required String text, required bool isSelected, bool isActive = false}) {
    return Container(
      height: MediaQuery.of(context).size.height * Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR * .85,
      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.mainAccent 
          : isActive ? AppColors.white : AppColors.transparent,
        borderRadius: BorderRadius.all(
          Radius.circular(Dimensions.CARD_ROUNDING),
        ),
        border: Border.all(
          width: AppConstants.thickWhiteBorderWidth,
          color: isSelected ? AppColors.mainAccent : AppColors.white,
        ),
      ),
      child: TextDisplay(
        text: text,
        textAlign: TextAlignExtension.dialogInputTextAlign,
        fontWeight: FontWeightExtension.dialogInputValueFontWeight,
        fontColor: isSelected ? FontColor.dialogInputHint : FontColor.dialogInputValue,
      ),
    );
  }
}
