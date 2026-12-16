import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/toggle_button.dart';

class ModeSortRow extends StatelessWidget {
  const ModeSortRow({
    super.key,
    required this.isSesh,
    required this.modeFiltersOnPressed,
    required this.modeFilters
  });

  final bool isSesh;
  final Function(String) modeFiltersOnPressed;
  final ToggleButtonList modeFilters;

  @override
  Widget build(BuildContext context) {
    double buttonWidth = .23;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: Dimensions.XXLARGE_SPACE-3,
          ),
          child: ToggleButtons(
            constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width * buttonWidth,
                minHeight: Dimensions.XLARGE_SPACE,
            ),
            onPressed: (int index) => modeFiltersOnPressed(modeFilters.getKeyByIndex(index)),
            isSelected: modeFilters.getListValues.sublist(0, 4),
            fillColor: AppColors.mainAccent,
            borderColor: AppColors.thickWhiteBorder,
            borderRadius: BorderRadiusExtension.thickBorderRadius,
            borderWidth: AppConstants.thickWhiteBorderWidth,
            selectedBorderColor: AppColors.mainAccent,
            children: _buildTextWidgets(modeFilters.getListValues, 0, 4),
          ),
        ),
        Transform.translate(
          offset: Offset(0, -4),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: Dimensions.XXLARGE_SPACE-3,
            ),
            child: ToggleButtons(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width * buttonWidth,
                minHeight: Dimensions.XLARGE_SPACE,
              ),
              onPressed: (int index) => modeFiltersOnPressed(modeFilters.getKeyByIndex(index + 4)),
              isSelected: modeFilters.getListValues.sublist(4, isSesh? 6 : 8),
              fillColor: AppColors.mainAccent,
              borderColor: AppColors.thickWhiteBorder,
              borderRadius: BorderRadiusExtension.thickBorderRadius,
              borderWidth: AppConstants.thickWhiteBorderWidth,
              selectedBorderColor: AppColors.mainAccent,
              children: _buildTextWidgets(modeFilters.getListValues, 4, isSesh? 6 : 8,),
            ),
          ),
        ),
        if (!isSesh)
        Transform.translate(
          offset: Offset(0, -8),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                    maxHeight: Dimensions.XXLARGE_SPACE-3,
              ),
            child: ToggleButtons(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width * buttonWidth,
                minHeight: Dimensions.XLARGE_SPACE,
              ),
              onPressed: (int index) => modeFiltersOnPressed(modeFilters.getKeyByIndex(index + 8)),
              isSelected: modeFilters.getListValues.sublist(8, 12),
              fillColor: AppColors.mainAccent,
              borderColor: AppColors.thickWhiteBorder,
              borderRadius: BorderRadiusExtension.thickBorderRadius,
              borderWidth: AppConstants.thickWhiteBorderWidth,
              selectedBorderColor: AppColors.mainAccent,
              children: _buildTextWidgets(modeFilters.getListValues, 8, 12),
            ),
          ),
        )
      ],
    );
  }

  List<Widget> _buildTextWidgets(List<bool> isSelectedFields, int listStartIndex, int listEndIndex) {
    List<String> listTexts = modeFilters.getListTexts;
    List<String> listKeys =modeFilters.getListKeys;

    listTexts = _breakHomeVisitIntoTwoRows(listTexts, listKeys);

    List<Widget> textWidgets = [];
    for (int x = listStartIndex; x < listEndIndex; x++) {
      if (isSelectedFields[x]) {
        textWidgets.add(
          FittedBox(
            child: Text(listTexts[x] == AppLanguage.personal ? AppLanguage.oneOnOneNumeric : listTexts[x],
            textAlign: TextAlign.center,
              style: TextStyle(
                height: 1.1,
                color: AppColors.white, 
                fontWeight: FontWeight.bold,
                fontSize: FontSize.normalPlus.fontSize
              )
            ),
          )
        );
      } else {
        textWidgets.add(
          FittedBox(
            child: Text(listTexts[x],
            textAlign: TextAlign.center,
              style: TextStyle(
                height: 1.1,
                color: AppColors.deepBlue, 
                fontSize: FontSize.normalPlus.fontSize,
                fontWeight: FontWeight.bold
              )
            ),
          )
        );
      }
    }
    return textWidgets;
  }

  _breakHomeVisitIntoTwoRows(List<String> listTexts, List<String> listKeys) {
    if (listKeys.contains(AppConstants.programModeHomeVisit)) {
      int index = listKeys.indexOf(AppConstants.programModeHomeVisit);
      listTexts[index] = "${listTexts[index].split(" ")[0]}\n${listTexts[index].split(" ")[1]}";
    }
    return listTexts;
  }
}