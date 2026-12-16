import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/text_display.dart';

class StudyEditViewTitleInput extends StatelessWidget {
  const StudyEditViewTitleInput({super.key, required this.post, required this.onTitleChange});

  final StudyPost post;
  final Function(String) onTitleChange;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * Dimensions.SPU_TEXTBOX_INPUT_HEIGHT_FACTOR,
      child: EditableTextDisplay(
        textAlign: TextAlign.center,
        hintText: AppLanguage.studyTitle,
        hintStyle: TextStyle(color: AppColors.white),
        text: post.title,
        fontWeight: FontWeight.bold,
        fontSize: FontSize.header,
        rowAlign: MainAxisAlignment.start,
        isEditable: false,
        onDone: (String newValue) => onTitleChange(newValue),
        maxLength: 60,
        border: OutlineInputBorder(
          borderSide: BorderSide(
              color: AppColors.thickWhiteBorder, width: AppConstants.thickWhiteBorderWidth),
          borderRadius: BorderRadius.all(
            Radius.circular(Dimensions.CARD_ROUNDING),
          ),
        ),
      ),
    );
  }
}
