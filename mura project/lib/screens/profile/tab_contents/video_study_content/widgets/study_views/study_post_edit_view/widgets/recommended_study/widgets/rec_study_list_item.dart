import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/blocked_function.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/recommended_study/widgets/rec_study_dialog.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/short_descr_dialog.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/options_menu.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/video_player/widgets/lock_icon_on_tap_dialog.dart';

class StudyEditViewRecommendedReferencedStudyListItem extends StatefulWidget {
  const StudyEditViewRecommendedReferencedStudyListItem(
      {super.key,
      required this.recRefPost,
      required this.onStudyTap,
      this.allUserStudys,
      required this.fullPost,
      this.onRecStudyNameChange,
      this.isPublished = false,
      this.currentUserInfo,
      required this.recRefPostAuthorName,
      required this.isRecommended,
      required this.isProgram});

  final StudyPost recRefPost;
  final Function(StudyPost) onStudyTap;
  final List<StudyPost>? allUserStudys;
  final StudyPost fullPost;
  final Function(StudyPost)? onRecStudyNameChange;
  final bool isPublished;
  final UserInfo? currentUserInfo;
  final String recRefPostAuthorName;
  final bool isRecommended;
  final bool isProgram;

  @override
  State<StudyEditViewRecommendedReferencedStudyListItem> createState() =>
      _StudyEditViewRecommendedReferencedStudyListItemState();
}

class _StudyEditViewRecommendedReferencedStudyListItemState
    extends State<StudyEditViewRecommendedReferencedStudyListItem> {
  late Future _programsListFuture;

  @override
  void initState() {
    Database database = Database(userId: "");
    _programsListFuture = database.downloadUserPrograms(progUserId: widget.recRefPost.author);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    double size = MediaQuery.of(context).size.height * .1;

    return widget.recRefPost.author == userModel.userId
        ? _mainContent(size, userModel)
        : FutureBuilder(
            future: _programsListFuture,
            builder: (context, AsyncSnapshot snapshot) {
              List<Program> finalProgramList = [];
              if (snapshot.connectionState != ConnectionState.done) {
                return LoadingIndicator();
              } else {
                if (snapshot.hasData) {
                  Map<String, dynamic> programMaps = DatabaseCleaningMethods.purifyDatabaseQuerySnapshot(snapshot.data);
                  for (MapEntry map in programMaps.entries) {
                    Program program = Program.fromMap(map.value);
                    program.id = map.key;
                    finalProgramList.add(program);
                  }
                  return _mainContent(size, userModel, finalProgramList: finalProgramList);
                } else {
                  return Container();
                }
              }
            });
  }

  Widget _mainContent(double size, UserModel userModel, {List<Program>? finalProgramList}) =>
      Padding(
          padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
          child: widget.isPublished
              ? GestureDetector(
                  child: _listItem(size), onTap: () => _onTap(context, userModel, finalProgramList))
              : OptionsMenu(
                  customChild: _listItem(size),
                  listItems: [
                    OptionsMenuItem(
                      icon: Icons.edit,
                      text: TextDisplay(
                          text: AppLanguage.editPhrase,
                          fontSize: FontSize.large,
                          fontColor: FontColor.primary),
                      onTap: () => AppDialog.glassDialog(context,
                          barrierDismissible: false,
                          content: StudyEditViewShortDescriptionDialog(
                              shortDescription: widget.recRefPost.shortDescription,
                              onSave: (String newDesc) async {
                                widget.recRefPost.shortDescription = newDesc;
                                Database database = Database(userId: "");
                                UserModel userModel = UserModel.of(context);
                                await database.updateStudyPost(
                                    studyUserId: userModel.userId,
                                    update: widget.recRefPost.toMap());
                                if (widget.onRecStudyNameChange != null) {
                                  widget.onRecStudyNameChange!(widget.recRefPost);
                                }
                              })),
                      isLast: false,
                    ),
                    OptionsMenuItem(
                      icon: Icons.recommend,
                      text: TextDisplay(
                          text: AppLanguage.recommend,
                          fontSize: FontSize.large,
                          fontColor: FontColor.primary),
                      onTap: () => recommendedStudysDialog(
                          context, widget.onStudyTap, widget.fullPost, widget.allUserStudys),
                      isLast: true,
                    )
                  ],
                ));

  Widget _listItem(double size) => Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Avatar(
          height: size,
          width: size,
          sourceUrl: widget.recRefPost.avatar ?? "",
          imageSource: MediaSourceType.web,
          tapDisabled: true,
          makeCircle: true,
          customBorder: Border.all(color: AppColors.white, width: 3),
        ),
        SizedBox(
            width: size,
            child: TextDisplay(
              text: widget.isRecommended
                  ? widget.recRefPost.shortDescription
                  : widget.recRefPostAuthorName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
              textAlign: TextAlign.center,
            ))
      ]);

  void _onTap(BuildContext context, UserModel userModel, List<Program>? programsList) {
    if (programsList != null && _isLocked(userModel, programsList)) {
      if (widget.currentUserInfo != null) {
        AppDialog.glassDialog(context,
            content: VideoStudyLockIconOnTapDialog(
              programsList: programsList,
              currentUserInfo: widget.currentUserInfo!,
              isStudy: true,
              videoStudyId: widget.recRefPost.id!,
              checklist: widget.currentUserInfo!.checklist!,
            ));
      }
    } else {
      Navigation.openPublishedStudyPost(
        context,
        post: widget.recRefPost,
        currentUserInfo: widget.currentUserInfo,
        isProgram: widget.isProgram
      );
    }
  }

  bool _isLocked(UserModel userModel, List<Program> programsList) {
    return isVideoStudyLockedForUser(
      programsList: programsList,
      videoStudy: widget.recRefPost,
      userModel: userModel,
    );
  }
}
