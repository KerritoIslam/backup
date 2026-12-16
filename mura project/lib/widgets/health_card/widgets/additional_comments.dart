import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/text_display.dart';

class HealthCardAdditionalComments extends StatelessWidget {
  const HealthCardAdditionalComments({
    super.key,
    required this.controller,
    required this.fontColor,
    required this.currentUserIsHealthCardOwner
  });

  final TextEditingController controller;
  final FontColor fontColor;
  final bool currentUserIsHealthCardOwner;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextDisplay(
          text: AppLanguage.healthCardAdditionalComments,
          textAlign: TextAlign.start,
          fontColor: fontColor,
        ),
        DialogInputField(
          controller: controller,
          type: DialogInputType.string,
          multiline: true,
          disabled: !currentUserIsHealthCardOwner
        )
      ],
    );
  }
}