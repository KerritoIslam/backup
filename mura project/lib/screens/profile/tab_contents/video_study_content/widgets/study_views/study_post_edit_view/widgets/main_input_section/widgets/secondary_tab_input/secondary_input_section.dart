import 'package:flutter/material.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/secondary_tab_input/widgets/list_input.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/secondary_tab_input/widgets/checklist_input.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/paragraph_input_section/paragraph_input.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/secondary_tab_input/widgets/table_input.dart';

class StudyEditViewSecondaryTabInputSection extends StatelessWidget {
  const StudyEditViewSecondaryTabInputSection({
    super.key,
    required this.post,
    required this.tabType,
    required this.onChangeStudy,
    required this.isPublished,
    required this.allUserStudys,
    required this.userFavedStudys,
    required this.citedStudyAuthorsUserInfos,
    required this.isBackSelected,
    required this.userId,
  });

  final StudyPost post;
  final String userId;
  final StudyPostSecondaryTabType tabType;
  final Function(StudyPost) onChangeStudy;
  final bool isBackSelected;
  final bool isPublished;
  final List<StudyPost> allUserStudys;
  final List<StudyPost> userFavedStudys;
  final List<UserInfo> citedStudyAuthorsUserInfos;

  @override
  Widget build(BuildContext context) {
    return _getSecondaryTabType();
  }

  Widget _getSecondaryTabType() {
    switch (tabType) {
      case StudyPostSecondaryTabType.paragraph:
        return _paragraph;
      case StudyPostSecondaryTabType.list:
        return _list;
      case StudyPostSecondaryTabType.table:
        return _table;
      case StudyPostSecondaryTabType.checklist:
        return _checklist;
    }
  }

  Widget get _paragraph => StudyEditViewParagraphInput(
        post: post,
        onChangeStudy: onChangeStudy,
        isPublished: isPublished,
        isPrimaryTab: false,
        allUserStudys: allUserStudys,
        userFavedStudys: userFavedStudys,
        citedStudyAuthorsUserInfos: citedStudyAuthorsUserInfos,
      );

  Widget get _list => StudyEditViewSecondaryTabListInput(
      post: post,
      onChange: (List<List<dynamic>>? newValue) {
        post.secondaryTabListEntries = newValue;
        onChangeStudy(post);
      },
      isPublished: isPublished);

  Widget get _table => StudyEditViewSecondaryTabTableInput(
      post: post,
      onChangeTableEntries: (List<List<String>> newValue) {
        post.secondaryTabTableEntries = newValue;
        onChangeStudy(post);
      },
      isPublished: isPublished);

  Widget get _checklist => StudyEditViewSecondaryTabChecklistInput(
      post: post,
      curUserId: userId,
      onChange: (List<List<dynamic>>? newValue) {
        post.secondaryTabChecklistEntries =
            newValue ?? post.secondaryTabChecklistEntries;
        onChangeStudy(post); 
      },
      isBackSelected: isBackSelected,
      isPublished: isPublished);
}
