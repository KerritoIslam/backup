import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/space.dart' as sp;

import '../../../miscellaneous/constants/dimensions.dart';

class TitleAvatarRow extends StatefulWidget {
  const TitleAvatarRow(
      {super.key,
      this.isDisabled = false,
      required this.seshProgram,
      required this.onSeshProgramChange,
      this.changedImage = false,
      this.onImageSelect,
      this.isSesh = false});
  final bool isDisabled;
  final dynamic seshProgram;
  final Function(dynamic) onSeshProgramChange;
  final bool changedImage;
  final Function(File?)? onImageSelect;
  final bool isSesh;

  @override
  State<TitleAvatarRow> createState() => _TitleAvatarRowState();
}

class _TitleAvatarRowState extends State<TitleAvatarRow> {
  TextEditingController titleController = TextEditingController();
  FocusNode titleFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.seshProgram != null) titleController.text = widget.seshProgram.title;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            flex: 6,
            child: Opacity(
              opacity: widget.isDisabled ? AppConstants.disabledOpacity : 1,
              child: DialogInputField(
                disabled: widget.isDisabled,
                controller: titleController,
                title: widget.isSesh? AppLanguage.seshTitle : AppLanguage.programTitleHint,
                type: DialogInputType.string, 
                onChanged: (String value) {
                  dynamic updatedSeshProgram;
                  if (widget.seshProgram is Program) {
                    updatedSeshProgram = Program.fromMap(widget.seshProgram.toMap());
                  } else {
                    updatedSeshProgram = Sesh.fromMap(widget.seshProgram.toMap());
                  }
                  updatedSeshProgram.title = titleController.text;
                  widget.onSeshProgramChange(updatedSeshProgram);
                },
                textMaxLength: AppConstants.programTitleCharacterLimit,
              ),
            )
          ),
        if (!widget.isSesh) ...[
          sp.Space(
            spacing: sp.Spacing.xsmall,
          ),
          Expanded(
            child: Avatar(
              sourceUrl: widget.seshProgram.avatar,
              imageSource: MediaSourceType.web,
              height: MediaQuery.of(context).size.height * Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR,
              width: MediaQuery.of(context).size.height * .07,
              onTap: () async {
                final imageFile = await AppMethods.importGalleryImage();
                widget.onImageSelect?.call(imageFile);
              },
            ),
          )
        ]
      ],
    );
  }
}
