import 'package:flutter/material.dart';
import 'package:mura/extensions/text_editing_controller.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/custom_text_selection_controls.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class StudyEditViewParagraphInput extends StatelessWidget {
  const StudyEditViewParagraphInput({
    super.key,
    required this.post,
    required this.isPublished,
    required this.isPrimaryTab,
    required this.onChangeStudy,
    this.allUserStudys,
    this.userFavedStudys,
    this.citedStudyAuthorsUserInfos,
  });

  final StudyPost post;
  final bool isPublished;
  final bool isPrimaryTab;
  final Function(StudyPost) onChangeStudy;
  final List<StudyPost>? allUserStudys;
  final List<StudyPost>? userFavedStudys;
  final List<UserInfo>? citedStudyAuthorsUserInfos;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: isPublished
            ? EdgeInsets.fromLTRB(
                Dimensions.LARGE_MARGIN,
                Dimensions.LARGE_MARGIN,
                Dimensions.LARGE_MARGIN,
                Dimensions.XXLARGE_MARGIN)
            : EdgeInsets.only(top: Dimensions.LARGE_MARGIN),
        child: Align(
          alignment: Alignment.topLeft,
          child: isPublished
              ? RichText(
                  //textHeightBehavior: TextHeightBehavior(applyHeightToFirstAscent: false, applyHeightToLastDescent: true),
                  text: StudyStylableTextFieldController.applyAllStyleSpans(
                      isPrimaryTab
                          ? post.mainTabContent
                          : post.secondaryTabParagraphContent ?? "",
                      study: post,
                      isPrimary: isPrimaryTab,
                      isEditor: !isPublished,
                      citedStudyAuthorsUserInfos: citedStudyAuthorsUserInfos))
              : EditableTextDisplay(
                  maxLines: null,
                  isDense: true,
                  enableReturnIcon: true,
                  hintStyle: TextStyle(fontSize: FontSize.large.fontSize),
                  hintText: AppLanguage.description,
                  text: isPrimaryTab
                      ? post.mainTabContent
                      : post.secondaryTabParagraphContent ?? "",
                  textWidget: RichText(
                      text: StudyStylableTextFieldController.applyAllStyleSpans(
                          isPrimaryTab
                              ? post.mainTabContent
                              : post.secondaryTabParagraphContent ?? "",
                          study: post,
                          isPrimary: isPrimaryTab,
                          isEditor: !isPublished)),
                  isEditable: false,
                  onDone: (String newValue) {
                    isPrimaryTab
                        ? post.mainTabContent = newValue
                        : post.secondaryTabParagraphContent = newValue;
                    onChangeStudy(post);
                  },
                  selectionControls: CustomTextSelectionControls(
                    study: post,
                    onChangeStyles: onChangeStudy,
                    allUserStudys: allUserStudys!,
                    userFavedStudys: userFavedStudys!,
                    isPrimaryTab: isPrimaryTab,
                  ),
                  controller: StudyStylableTextFieldController(
                    text: isPrimaryTab
                        ? post.mainTabContent
                        : post.secondaryTabParagraphContent ?? "",
                    study: post,
                    isPrimary: isPrimaryTab,
                    isEditor: !isPublished,
                  )),
        ));
  }
}
