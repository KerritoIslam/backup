import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/response_type.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/recommended_study/recommended_study_list.dart';
import 'package:mura/widgets/text_display.dart';

class StudyEditViewRecommendedStudysResponseTypeTabs extends StatelessWidget {
  const StudyEditViewRecommendedStudysResponseTypeTabs({
    super.key,
    required this.post,
    required this.userInfo,
    required this.onStudyTap,
    required this.allUserStudys,
    required this.onRecStudyNameChange,
    required this.controller,
    required this.onResponseTypeIsOpenTap,
    required this.isProgram, 
  });

  final StudyPost post;
  final UserInfo userInfo;
  final Function(StudyPost) onStudyTap;
  final List<StudyPost> allUserStudys;
  final Function(StudyPost) onRecStudyNameChange;
  final TabController controller;
  final Function(bool) onResponseTypeIsOpenTap;
  final bool isProgram;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SizedBox(
          width: double.infinity,
          height: Dimensions.TABBAR_HEIGHT / 2,
          child: Align(
              alignment: Alignment.center,
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                controller: controller,
                labelPadding: EdgeInsets.symmetric(horizontal: Dimensions.XXLARGE_MARGIN),
                indicator: UnderlineTabIndicator(),
                labelColor: FontColor.white.color,
                unselectedLabelColor: FontColor.primary.color,
                labelStyle: TextStyle(
                  fontSize: FontSize.normal.fontSize,
                  fontWeight: FontWeight.bold,
                ),
                tabs: [
                  Tab(child: Container(padding: EdgeInsets.only(bottom: 3),child: Text(AppLanguage.recommendOtherStudys),),),
                  Tab(child: Container(padding: EdgeInsets.only(bottom: 3),child: Text(AppLanguage.responseType),),),
                ],
              ))),
      if (controller.index == 0) ...[
        Expanded(
            child: StudyEditViewRecommendedReferencedStudysList(
          post: post,
          onStudyTap: onStudyTap,
          allUserStudys: allUserStudys,
          onRecStudyNameChange: onRecStudyNameChange,
          recommendedReferencedStudys:
              allUserStudys.where((study) => post.recommendedStudys!.contains(study.id)).toList(),
          currentUserInfo: userInfo,
          citedStudyAuthorsUserInfos: const [],
          isProgram: isProgram,
        )),
      ] else ...[
        Expanded(
            child: StudyEditViewResponseTypeSelection(
          isOpen: post.isOpenChat,
          onTap: onResponseTypeIsOpenTap,
        ))
      ]
    ]);
  }
}
