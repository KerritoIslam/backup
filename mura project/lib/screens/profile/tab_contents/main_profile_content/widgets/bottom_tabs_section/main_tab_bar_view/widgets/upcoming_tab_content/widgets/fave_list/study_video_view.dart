import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/upcoming_tab_content/widgets/delete_private_upcoming_faved.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/blocked_function.dart';
import 'package:mura/widgets/dialogs/program_agenda_pu.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/video_player/widgets/lock_icon.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/widgets/icon_fill_stack.dart';

class StudyVideoView extends StatefulWidget {
  const StudyVideoView({
    super.key,
    required this.studyVideo,
    this.reloadPage,
    required this.isStudy,
    this.onUnFave,
    required this.currentUsersInfo,
  });
  final VideoStudy studyVideo;
  final Function()? reloadPage;
  final bool isStudy;
  final Function(String)? onUnFave;
  final UserInfo currentUsersInfo;

  @override
  State<StudyVideoView> createState() => _StudyVideoViewState();
}

class _StudyVideoViewState extends State<StudyVideoView> {
  late UserModel userModel;
  late Database database;
  String errorMessage = "";
  bool showSeshBeVigilantWarning = true;
  bool isExpanded = false;
  late double height;
  bool _isFaved = true;

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    height = 55;
    if (widget.studyVideo.isPrivate) {
      return DeletedPrivateUpcomingFaved(
        faveId: widget.studyVideo.id ?? '',
        database: database,
        object: (widget.isStudy) ? AppConstants.study : AppConstants.video,
        isPrivate: true);
    } else {
      return FutureBuilder<dynamic>(
        future: database.downloadUserPrograms(progUserId: widget.studyVideo.author),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return _studyVideoMainContent(null, context, []);
          var rawMap = DatabaseCleaningMethods.purifyDatabaseQuerySnapshot(snapshot.data);
          List<Program> programsList = [];
          rawMap.forEach((key, value) {
            Program program = Program.fromMap(value);
            program.id = key;
            programsList.add(program);
          });
          bool isLocked = isVideoStudyLockedForUser(
              programsList: programsList,
              userModel: userModel,
              videoStudy: widget.studyVideo);

          return _studyVideoMainContent(isLocked, context, programsList);
        },
      );
    }
  }

  GlassContainer _studyVideoMainContent(bool? isLocked, BuildContext context, List<Program> programsList) => GlassContainer(
      rounding: BorderRadius.zero,
      height: height,
      onTap: () async {
        if (isLocked == null) return;
        if (!isLocked) {
          if (widget.isStudy) {
            Navigation.openPublishedStudyPost(context,
                post: widget.studyVideo as StudyPost,
                currentUserInfo: widget.currentUsersInfo,
                isProgram: false);
          } else {
            Navigation.openProfile(context, userId: widget.studyVideo.author, startPageIndex: 3);
          }
        } else {
          final programIndex = programsList.indexWhere((element) {
            final listObject = (widget.isStudy) ? element.linkedStudys : element.linkedVideos;
            return listObject.contains(widget.studyVideo.id);
          });
          if (programIndex == -1) return;
          final program = programsList[programIndex];
          programAgendaSlidingPopUp(context,
              programId: program.id,
              program: program);
        }
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                    height: 55,
                    width: MediaQuery.of(context).size.width,
                    child: Row(children: [
                      if (isLocked == true)
                        VideoStudyLockIcon(
                          currentUserInfo: widget.currentUsersInfo,
                          videoStudyId: widget.studyVideo.id!,
                          isStudy: widget.isStudy,
                        ),
                      if (isLocked == null) LoadingIndicator(),
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: MediaQuery.sizeOf(context).width,
                              child: TextDisplay(
                                  text: widget.studyVideo.title * 2,
                                  fontSize: FontSize.header,
                                  fontWeight: FontWeight.w600,
                                  overflow: TextOverflow.ellipsis),
                            ),
                            if (!isExpanded)
                              Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: Dimensions.SLIM_MARGIN,
                                      vertical: Dimensions.THIN_MARGIN),
                                  child: TextDisplay(
                                    text: (widget.studyVideo.datetime ?? DateTime.now())
                                        .chatFormatted,
                                    textAlign: TextAlign.start,
                                  )),
                          ])
                    ]))
              ]),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 22,
              alignment: Alignment.center,
              child: Image.asset(
                widget.isStudy ? Assets.study_upcoming : Assets.video_upcoming,
                height: widget.isStudy ? 16 : 22,
                width: widget.isStudy ? 16 : 22,
              ),
            ),
          ),
          if (!isExpanded)
            Positioned(
              top: -4,
              right: -4,
              child: IconFillStack(
                selectedWidget: TappableIcon(
                  Icons.bookmark,
                  size: 25,
                  color: AppColors.spcardcolor,
                  onTap: () async {
                    widget.studyVideo.faves!.remove(userModel.userId);
                    if (widget.isStudy) {
                      database.updateStudyPost(
                          studyUserId: widget.studyVideo.author,
                          update: (widget.studyVideo as StudyPost).toMap());
                    } else {
                      database.updateUserProfileVideo(
                          videoUserId: widget.studyVideo.author,
                          update: (widget.studyVideo as Video).toMap());
                    }
                    widget.onUnFave?.call(widget.studyVideo.id!);
                    AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
                    setState(() {
                      _isFaved = false;
                    });
                    await Future.delayed(AppConstants.waitUntilDelete);
                    database.removeUserFave(faveIdToRemove: widget.studyVideo.id!);
                    widget.reloadPage?.call();
                  }),
                unselectedWidget: TappableIcon(
                  Icons.bookmark_outline,
                  size: 30,
                  color: AppColors.white,
                  onTap: () async {
                    widget.studyVideo.faves!.remove(userModel.userId);
                    if (widget.isStudy) {
                      database.updateStudyPost(
                          studyUserId: widget.studyVideo.author,
                          update: (widget.studyVideo as StudyPost).toMap());
                    } else {
                      database.updateUserProfileVideo(
                          videoUserId: widget.studyVideo.author,
                          update: (widget.studyVideo as Video).toMap());
                    }
                    widget.onUnFave?.call(widget.studyVideo.id!);
                    AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
                    setState(() {
                      _isFaved = false;
                    });
                    await Future.delayed(AppConstants.waitUntilDelete);
                    database.removeUserFave(faveIdToRemove: widget.studyVideo.id!);
                    widget.reloadPage?.call();
                  },
                ),
                isSelected: _isFaved,
                fillLeft: 2.5,
                fillTop: 1.8,
              ),
            ),
        
        ],
      ),
    );
}
