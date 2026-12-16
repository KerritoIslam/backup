import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/text_display.dart';

List<Widget> personalProgramNewClientPopUpScreens(
  BuildContext context,
  PageController programScreensPageController
) => [
  _textDisplay(AppLanguage.personalProgramNewClientBubble1Text),
  Column(
    children: [
      Expanded(
        child: _textDisplay(AppLanguage.personalProgramNewClientBubble2Text),
      ),
      BaseButton(
        text: AppLanguage.personalProgramNewClientInfoNeededButtonText,
        onTap: () {
          Navigator.pop(context);
          programScreensPageController.jumpToPage(0);
        },
      )
    ],
  )
];

Widget _textDisplay(String text) => 
  Center(
    child: TextDisplay(
      text: text,
      textAlign: AppDialog.dialogTextAlignment,
      fontSize: AppDialog.dialogFontSize,
      fontWeight: AppDialog.dialogFontWeight,
      fontColor: AppDialog.dialogFontColor,
    )
  );