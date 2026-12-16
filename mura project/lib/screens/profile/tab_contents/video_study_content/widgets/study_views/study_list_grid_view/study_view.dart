import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_list_grid_view/study_video_ellipses_tappable.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/study_post_edit_view.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/widgets/video_player/widgets/lock_icon.dart';

class StudyView extends StatelessWidget {
  const StudyView({
    super.key,
    required this.isInGridView,
    required this.post,
    this.profileBelongsToUser = false,
    this.onUpsert,
    this.onDelete,
    this.onFaved,
    this.isFaved = false,
    this.onRemoveFromProgram,
    this.onAddToProgram,
    this.isProgram = false,
    this.isBcast = false,
    required this.userInfo,
    this.allUserStudys,
    this.userFavedStudys,
    required this.isLocked,
    this.programsList,
    this.index,
  });

  final bool isInGridView;
  final StudyPost post;
  final bool profileBelongsToUser;
  final Function(StudyPost, bool)? onUpsert;
  final VoidCallback? onDelete;
  final Function(bool)? onFaved;
  final bool isFaved;
  final VoidCallback? onRemoveFromProgram;
  final VoidCallback? onAddToProgram;
  final bool isProgram;
  final bool isBcast;
  final UserInfo userInfo;
  final List<StudyPost>? allUserStudys;
  final List<StudyPost>? userFavedStudys;
  final bool isLocked;
  final List<Program>? programsList;
  final int? index;

  @override
  Widget build(BuildContext context) {
    double gridCellHeight = (MediaQuery.of(context).size.width / (2 * 1.02)) -
        Dimensions.THIN_MARGIN;
    double gridCellWidth = MediaQuery.of(context).size.width - Dimensions.THIN_MARGIN;

    return Padding(
        padding: EdgeInsets.fromLTRB(
            index == null || index! % 2 == 0
                ? Dimensions.THIN_MARGIN
                : Dimensions.THIN_MARGIN / 2,
            0,
            index == null || index! % 2 == 0
                ? Dimensions.THIN_MARGIN / 2
                : Dimensions.THIN_MARGIN,
            isInGridView ? Dimensions.THIN_MARGIN / 2 : 0),
        child: GlassContainer(
            height: !isInGridView ? 55 : gridCellHeight,
            rounding: BorderRadius.zero,
            onTap: () => _onTap(context),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isInGridView)
                  Expanded(
                      flex: isBcast ? 2 : 1,
                      child: Stack(children: [
                        _coverPhoto(context, gridCellHeight, gridCellWidth),
                      ])),
                SizedBox(
                    height: isInGridView ? 60 : 55,
                    child: Row(children: [
                      if (isLocked) ...[_lockIcon(context)],
                      Expanded(
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                        Expanded(
                            child: Row(children: [
                          _title,
                          if (!isInGridView)
                            Padding(
                                padding: EdgeInsets.only(top: 5),
                                child: _ellipses(context,
                                    color: FontColor.primary.color))
                        ])),
                        if (!isInGridView) _dateDraft
                      ]))
                    ]))
              ],
            )));
  }

  Widget _coverPhoto(BuildContext context, double height, double width) =>
      Container(
          color: AppColors.mainAccent,
          margin: EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN),
          child: Avatar(
            sourceUrl: post.avatar ?? "",
            height: height,
            width: width,
            shouldRound: false,
            onTap: () => _onTap(context),
          ));

  Widget _lockIcon(BuildContext context) => SizedBox(
      height: MediaQuery.of(context).size.height * .1,
      child: VideoStudyLockIcon(
        isProgram: isProgram,
        programsList: programsList!
            .where((prog) => prog.linkedStudys.contains(post.id))
            .toList(),
        currentUserInfo: userInfo,
        isStudy: true,
        videoStudyId: post.id!,
      ));

  Widget get _title => Expanded(
      child: Align(
          alignment: isInGridView ? Alignment.center : Alignment.centerLeft,
          child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.THIN_MARGIN),
              child: TextDisplay(
                text: post.title,
                textAlign: isInGridView ? TextAlign.center : TextAlign.left,
                fontSize: FontSize.header,
                fontWeight: FontWeight.bold,
                maxLines: isInGridView ? 2 : 1,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
              ))));

  Widget _ellipses(BuildContext context, {Color? color}) =>
      VideoStudyViewEllipsesTappable(
        postVideo: post,
        userInfo: userInfo,
        reloadPage: () {},
        onEdit: () => SlidingPopUp.slidingPopUpBottom(context,
            height: SlidingPopUpHeight.almostFull,
            title: post.isDraft ? AppLanguage.newStudy : AppLanguage.currentStudy,
            child: StudyPostEditView(
              isEdit: true,
              post: post,
              upsert: (StudyPost post, bool changedImage) =>
                  onUpsert!(post, changedImage),
              userInfo: userInfo,
              allUserStudys: allUserStudys ?? [],
              userFavedStudys: userFavedStudys ?? [],
              isProgram: isProgram,
            )),
        onDelete: onDelete!,
        onFaved: onFaved!,
        onAddToProgram: onAddToProgram,
        isFaved: isFaved,
        onRemoveFromProgram: onRemoveFromProgram,
        isProgram: isProgram,
        color: color,
      );

  Widget get _dateDraft => Align(
        alignment: Alignment.centerLeft,
        child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Dimensions.SLIM_MARGIN,
                vertical: Dimensions.THIN_MARGIN),
            child: TextDisplay(
              text: post.isDraft
                  ? AppLanguage.draft
                  : (post.datetime ?? DateTime.now()).chatFormatted,
              textAlign: TextAlign.start,
            )),
      );

  void _onTap(BuildContext context) {
    if (!isLocked) {
      Navigation.openPublishedStudyPost(
        context,
        post: post,
        belongsToUser: profileBelongsToUser,
        currentUserInfo: userInfo,
        isProgram: isProgram);
    }
  }
}
