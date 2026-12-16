import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/recommended_study/widgets/rec_study_list_item.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/recommended_study/widgets/rec_study_dialog.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';

class StudyEditViewRecommendedReferencedStudysList extends StatelessWidget {
  const StudyEditViewRecommendedReferencedStudysList({
    super.key,
    required this.post,
    required this.onStudyTap,
    this.allUserStudys,
    this.recommendedReferencedStudys,
    this.onRecStudyNameChange,
    this.isPublished = false,
    this.currentUserInfo,
    required this.citedStudyAuthorsUserInfos,
    this.isRecommended = true,
    required this.isProgram, 
  });

  final StudyPost post;
  final Function(StudyPost) onStudyTap;
  final List<StudyPost>? allUserStudys;
  final List<StudyPost>? recommendedReferencedStudys;
  final Function(StudyPost)? onRecStudyNameChange;
  final bool isPublished;
  final UserInfo? currentUserInfo;
  final List<UserInfo> citedStudyAuthorsUserInfos;
  final bool isRecommended;
  final bool isProgram;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
          child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: recommendedReferencedStudys!.length + (isPublished ? 0 : 1),
              shrinkWrap: true,
              itemBuilder: (context, index) {
                if (index == recommendedReferencedStudys!.length &&
                    recommendedReferencedStudys!.length < AppConstants.studyMaxRecommended &&
                    !isPublished) {
                  return _addIcon(context, recommendedReferencedStudys!.isEmpty);
                }
                StudyPost recRefPost = isPublished
                    ? recommendedReferencedStudys!
                        .singleWhere((study) => study.id == recommendedReferencedStudys![index].id)
                    : allUserStudys!
                        .singleWhere((study) => study.id == recommendedReferencedStudys![index].id);
                return StudyEditViewRecommendedReferencedStudyListItem(
                  recRefPost: recRefPost,
                  onStudyTap: onStudyTap,
                  allUserStudys: allUserStudys,
                  fullPost: post,
                  onRecStudyNameChange: onRecStudyNameChange,
                  isPublished: isPublished,
                  currentUserInfo: currentUserInfo,
                  recRefPostAuthorName: citedStudyAuthorsUserInfos.isNotEmpty
                      ? citedStudyAuthorsUserInfos
                          .firstWhere((user) => user.userId == recRefPost.author)
                          .generateFullName(
                              andTitle: true, andLastName: false, andMiddleInitial: false)
                      : "",
                  isRecommended: isRecommended,
                  isProgram: isProgram,
                );
              })),
    ]);
  }

  Widget _addIcon(BuildContext context, bool listIsEmpty) {
    final double heightOfStudyPics = MediaQuery.of(context).size.height * .1;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: heightOfStudyPics,
          child: TappableIcon(Icons.add_circle_outline,
              size: MediaQuery.of(context).size.height * .05,
              color: AppColors.white,
              onTap: () => recommendedStudysDialog(context, onStudyTap, post, allUserStudys)),
        ),
        Offstage(
          offstage: listIsEmpty,
          child: Opacity(
            opacity: 0,
            child: SizedBox(
                width: heightOfStudyPics,
                child: TextDisplay(
                  text: "Line1 \n Line2",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  textAlign: TextAlign.center,
                )),
          ),
        )
      ],
    );
  }
}
