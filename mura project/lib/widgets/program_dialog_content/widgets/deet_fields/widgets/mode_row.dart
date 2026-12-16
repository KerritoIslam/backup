import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/extensions/border.dart';

class ModeRow extends StatelessWidget {
  const ModeRow({
    super.key, 
    required this.program, 
    required this.modeFiltersOnPressed,
    required this.listStartIndex,
    required this.listEndIndex,
    this.darkBorder = false,
    this.opacity = 1,
  });
  
  final bool darkBorder;
  final Program program;
  final Function(int) modeFiltersOnPressed;
  final int listStartIndex;
  final int listEndIndex;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    bool personal = false, group = false;
    if (program.isGroup != null) {personal = !program.isGroup!; group = program.isGroup!;}
    List<bool> isSelectedFields = [personal, group, program.inPerson, program.isVirtual, program.inGym, program.inPool, program.inStudio, program.isOutdoors, program.isOnField, program.isIndoors, program.homeVisit, program.onCourt];
    return Opacity(
      opacity: opacity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children:[
          ToggleButtons(
            constraints: BoxConstraints(
              minWidth: MediaQuery.of(context).size.width*.19, 
              maxWidth: MediaQuery.of(context).size.width*.19, 
              minHeight: MediaQuery.of(context).size.height*.04,
              maxHeight: MediaQuery.of(context).size.height*.04
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onPressed: (int index) => modeFiltersOnPressed(index),
            isSelected: isSelectedFields.sublist(listStartIndex, listEndIndex),
            fillColor: AppColors.mainAccent,
            borderColor: darkBorder? AppColors.deepBlue :AppColors.thickWhiteBorder,
            borderRadius: BorderRadiusExtension.thickBorderRadius,
            borderWidth: AppConstants.thickWhiteBorderWidth,
            selectedBorderColor: AppColors.mainAccent,
            children: _buildTextWidgets(isSelectedFields),
          )
        ]
      ),
    );
  }

   List<Widget> _buildTextWidgets(List<bool> isSelectedFields,) {
    List<String> listTexts = Program.programModeFilters.getListTexts;
    List<String> listKeys = Program.programModeFilters.getListKeys;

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