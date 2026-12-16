import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/custom_text_selection_controls.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:flutter/services.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'dart:math' as math;

class MaxLinesInputFormatters extends TextInputFormatter {
  MaxLinesInputFormatters(this.maxLines) : assert(maxLines == -1 || maxLines > 0);

  final int maxLines;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (maxLines > 0) {
      final regEx = RegExp("^.*((\n?.*){0,${maxLines - 1}})");
      String newString = regEx.stringMatch(newValue.text) ?? "";

      final maxLength = newString.length;
      if (newValue.text.runes.length > maxLength) {
        final TextSelection newSelection = newValue.selection.copyWith(
          baseOffset: math.min(newValue.selection.start, maxLength),
          extentOffset: math.min(newValue.selection.end, maxLength),
        );
        final RuneIterator iterator = RuneIterator(newValue.text);
        if (iterator.moveNext()) {
          for (int count = 0; count < maxLength; ++count) {
            if (!iterator.moveNext()) break;
          }
        }
        final String truncated = newValue.text.substring(0, iterator.rawIndex);
        return TextEditingValue(
          text: truncated,
          selection: newSelection,
          composing: TextRange.empty,
        );
      }
      return newValue;
    }
    return newValue;
  }
}

class StudyEditViewSecondaryTabChecklistInput extends StatefulWidget {
  const StudyEditViewSecondaryTabChecklistInput(
      {super.key,
      required this.post,
      this.onChange,
      required this.isBackSelected,
      required this.isPublished,
      required this.curUserId});

  final StudyPost post;
  final Function(List<List<dynamic>>?)? onChange;
  final bool isBackSelected;
  final bool isPublished;
  final String curUserId;

  @override
  State<StudyEditViewSecondaryTabChecklistInput> createState() =>
      _StudyEditViewSecondaryTabChecklistInputState();
}

class _StudyEditViewSecondaryTabChecklistInputState
    extends State<StudyEditViewSecondaryTabChecklistInput> {
  List<List<dynamic>> _checklistEntries = [
    [null,"", false]
  ];

  String curText = "";
  bool userIsReturning = false;

  @override
  void initState() {
    if (widget.post.secondaryTabChecklistEntries != null &&
        widget.post.secondaryTabChecklistEntries!.isNotEmpty) {
      _checklistEntries = widget.post.secondaryTabChecklistEntries ??
          [
            [null, "", false]
          ];  
    } else {
      _checklistEntries = [
        [null, "", false]
      ];
    }

    if (widget.isPublished) {
      if (widget.post.checklistUsersEntries!.containsKey(widget.curUserId)) {
        _checklistEntries =
            StudySecondaryTabChecklist.fromMap(widget.post.checklistUsersEntries![widget.curUserId])
                .toList();
      }
    }

    super.initState();
  }

  @override
  void dispose() {
    if (!widget.isBackSelected && !userIsReturning && widget.isPublished) {
      List<StudySecondaryTabChecklistRow> checklistRowList =
          _checklistEntries.map((e) => StudySecondaryTabChecklistRow(values: e)).toList();
      Map checklist = StudySecondaryTabChecklist(rows: checklistRowList).toMap();
      debugPrint(checklist.toString());
      widget.post.checklistUsersEntries![widget.curUserId] = checklist;

      widget.onChange != null ? widget.onChange!(null) : null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    
    Future<void> onTapImage(int checkItemIndex) async {
      if(_checklistEntries[checkItemIndex][0] != null) {
        setState(() {
          _checklistEntries[checkItemIndex][0] = null;
        });
      } else {
      final imageFile = await AppMethods.importGalleryImage();
      if (imageFile == null) return;
      setState(() {
          _checklistEntries[checkItemIndex][0] = imageFile.path;
        });
      }
    }
    
    return PopScope(
      canPop: userIsReturning,
      onPopInvoked: (didpop) => setState(() {
        userIsReturning = true;
      }),
      child: ListView.builder(
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: _checklistEntries.length,
        itemBuilder: (context, index) {
          bool isChecked = _checklistEntries[index][2] ?? false;
          return Padding(
            padding: widget.isPublished
                ? EdgeInsets.fromLTRB(Dimensions.LARGE_MARGIN, 0, Dimensions.LARGE_MARGIN, 0)
                : EdgeInsets.only(top: Dimensions.LARGE_MARGIN),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (!widget.isPublished)
                  !(_checklistEntries[index][0] ?? "").contains('file_picker')
                      ? IconButton(
                          onPressed: () async => await onTapImage(index),
                          icon: Icon(Icons.image_outlined),)
                      : Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Avatar(
                            width: 40,
                            height: MediaQuery.of(context).size.height *
                                Dimensions.SPU_TEXTBOX_INPUT_HEIGHT_FACTOR,
                            sourceUrl: _checklistEntries[index][0] ?? "",
                            imageSource: MediaSourceType.file,
                            onTap: () async => await onTapImage(index),
                          ),
                      ),
                Expanded(
                  child: TextFormField(
                    readOnly: widget.isPublished,
                    initialValue: _checklistEntries[index][1],
                    maxLines: 5,
                    minLines: 1,
                    textAlign: TextAlign.left,
                    textAlignVertical: TextAlignVertical.center,
                    style: TextStyle(
                        decoration: isChecked ? TextDecoration.lineThrough : TextDecoration.none,
                        fontSize: FontSize.large.fontSize,
                        color:
                            isChecked || !widget.isPublished ? AppColors.black : AppColors.white),
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      filled: true,
                      isDense: true,
                      fillColor: isChecked || !widget.isPublished
                          ? AppColors.transparent
                          : AppColors.mainAccent,
                      enabledBorder: UnderlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(
                            color: widget.isPublished
                                ? Colors.transparent
                                : AppColors.black), // Set underline color
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(
                            color: widget.isPublished
                                ? Colors.transparent  
                                : AppColors.black), // Set focused underline color
                      ),
                      prefixIcon: widget.isPublished ? (
                      _checklistEntries[index][0] != null ? Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Avatar(
                              width: 40,
                            height: MediaQuery.of(context).size.height *
                                Dimensions.SPU_TEXTBOX_INPUT_HEIGHT_FACTOR,
                            sourceUrl: _checklistEntries[index][0] ?? "",
                            imageSource: MediaSourceType.web,
                          ),
                      ) : null) :null,
                      contentPadding: widget.isPublished
                          ? EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN )
                          : EdgeInsets.zero,
                      suffixIcon: widget.isPublished
                          ? Checkbox(
                              side: MaterialStateBorderSide.resolveWith((states) => BorderSide(
                                  color: isChecked ? AppColors.mainAccent : AppColors.white)),
                              checkColor: AppColors.black,
                              activeColor: AppColors.white,
                              value: isChecked,
                              onChanged: (value) {
                                setState(() {
                                  _checklistEntries[index][2] = value!;
                                  isChecked = _checklistEntries[index][2];
                                });
                              })
                          : null,
                    ),
                    onChanged: (String newValue) {
                      setState(() {
                        curText = newValue;
                        _checklistEntries[index][1] = newValue;
                        widget.post.checklistUsersEntries = {};
                        
                        // Create a copy of the list for filtering
                        final nonEmptyEntries = _checklistEntries.where((li) => li[1].isNotEmpty).toList();
                        widget.onChange?.call(nonEmptyEntries);

                        // Check if we need to add a new entry
                        if (_checklistEntries.last[1].isNotEmpty && 
                            _checklistEntries.length < 30) {
                          _checklistEntries.add([null, "", false]);
                        }

                        // Check if we need to remove the last entry
                        if (_checklistEntries.length > 1 &&
                            _checklistEntries[_checklistEntries.length - 2][1].isEmpty &&
                            _checklistEntries.last[1].isEmpty) {
                          _checklistEntries.removeLast();
                        }
                      });
                    },
                    selectionControls: CustomTextSelectionControls(
                      study: widget.post,
                      onChangeStyles: (studyPost) {},
                      allUserStudys: [],
                      userFavedStudys: [],
                      isPrimaryTab: false,
                      isNonParagraph: true,
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );

    
  }
}
