import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';

class StudyEditViewBackArrow extends StatelessWidget {
  const StudyEditViewBackArrow({
    super.key,
    required this.onSaveDraft
  });

  final VoidCallback onSaveDraft;

  @override
  Widget build(BuildContext context) {
    return TappableIcon(
      Icons.arrow_back_rounded,
      size: kToolbarHeight * 0.65,
      color: AppColors.appbarIcons,
      onTap: () => AppDialog.twoButtonDialog(
        context,
        message: AppLanguage.studyEditViewBackArrowWarning,
        leftButtonColor: AppColors.stopAccent,
        leftButtonMessage: AppLanguage.yesLeave,
        onLeftClick: () {
          Navigator.of(context).pop();
        },
        rightButtonColor: AppColors.saveDraft,
        rightButtonMessage: AppLanguage.saveDraft,
        onRightClick: onSaveDraft
      )
    );
  }
}