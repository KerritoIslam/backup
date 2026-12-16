import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class StudyEditViewShortDescriptionDialog extends StatefulWidget {
  const StudyEditViewShortDescriptionDialog({
    super.key,
    required this.shortDescription,
    required this.onSave
  });
  
  final String shortDescription;
  final Function(String) onSave;

  @override
  State<StudyEditViewShortDescriptionDialog> createState() => _StudyEditViewShortDescriptionDialogState();
}

class _StudyEditViewShortDescriptionDialogState extends State<StudyEditViewShortDescriptionDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    _controller.text = widget.shortDescription;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: TextDisplay(
                text: AppLanguage.describeStudyInOnetoTwoWords,
                textAlign: TextAlign.center,
                fontSize: FontSize.header,
                fontWeight: FontWeight.bold,
                fontColor: FontColor.button,
              )
            )
          ),
          Expanded(
            child: DialogInputField(
              controller: _controller,
              title: "",
              type: DialogInputType.string,
              textMaxLength: AppConstants.studyShortDescriptionMaxLength
            )
          ),
          Space(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
            child: Row(
              children: [
                Expanded(
                  child: SaveButton(
                    onTap: (){
                      Navigator.pop(context);
                      widget.onSave(_controller.text);
                    },
                  )
                ),
                Space(),
                Expanded(
                  child: CancelButton(
                    onTap: () => Navigator.pop(context)
                  )
                )
              ]
            )
          )
        ],
      )
    );
  }
}