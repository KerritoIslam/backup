import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/checklist.dart';
import '../../../../../controllers/navigation.dart';
import '../../../../../objects/sesh_program.dart';
import '../../../../buttons.dart';

Widget joinEnterButton(BuildContext context,
    {required bool userIsParticipantInSesh,
    required Sesh sesh,
    required bool joinDisabled,
    required VoidCallback onTapJoin,
    required VoidCallback onTapEnter,
    required Checklist checklist,
    DateTime? lastOpened,
    bool isFaveSection = false}) {
  double? height =
      isFaveSection ? MediaQuery.of(context).size.height * .03 : null;
  double? width = joinEnterButtonWidth(context, isFaveSection: isFaveSection);
  bool checklistItemsLeft;
  checklistItemsLeft = checklist.getFalseCount() > 0;
  return userIsParticipantInSesh
      ? EnterButton(
          onTap: () => {
            checklistItemsLeft = checklist.getFalseCount() > 0,
            if (checklistItemsLeft)
              {
                AppMethods.showToast(context,
                    message: AppLanguage.checklistIncomplete)
              }
            else
              Navigation.goToSeshScreens(context, sesh: sesh, lastOpened: lastOpened)
          },
          height: height,
          width: width,
          isFave: isFaveSection,
          color: checklistItemsLeft
              ? AppColors.programDenied
              : AppColors.mainAccent,
        )
      : JoinButton(
          disabled: joinDisabled,
          height: height,
          width: width,
          color: checklistItemsLeft
              ? AppColors.programDenied
              : AppColors.mainAccent,
          onTap: () => {
                checklistItemsLeft = checklist.getFalseCount() > 0,
                if (checklistItemsLeft)
                  {
                    AppMethods.showToast(context,
                        message: AppLanguage.checklistIncomplete)
                  }
                else
                  onTapJoin()
              });
}

double joinEnterButtonWidth(context, {bool isFaveSection = false}) =>
    isFaveSection
        ? MediaQuery.of(context).size.width * .125
        : Dimensions.JOIN_ENTER_BUTTON_DEFAULT_WIDTH;
