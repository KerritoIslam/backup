import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/study_post_edit_view.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/profile_video_dialog/profile_video_dialog_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';

class ProfileVideoStudyUploadButton extends StatefulWidget {
  const ProfileVideoStudyUploadButton({
    super.key,
    required this.profileBelongsToUser,
    required this.profileVideoStudyType,
    required this.onVideoStudyUpload,
    required this.userInfo,
    this.allUserStudys,
    this.userFavedStudys,
    required this.isProgram,
    required this.createIconSize,
    required this.uploadIconSize,
  });

  final bool profileBelongsToUser;
  final ProfileVideoStudyType profileVideoStudyType;
  final Function(dynamic, bool) onVideoStudyUpload;
  final UserInfo? userInfo;
  final List<StudyPost>? allUserStudys;
  final List<StudyPost>? userFavedStudys;
  final bool isProgram;
  final double createIconSize;
  final double uploadIconSize;

  @override
  State<ProfileVideoStudyUploadButton> createState() => _ProfileVideoStudyUploadButtonState();
}

class _ProfileVideoStudyUploadButtonState extends State<ProfileVideoStudyUploadButton> {
  late Database database;
  late UserModel userModel;
  bool _shownFirstProfileVideoStudyUploadMessage = false;
  bool checklistItemsLeft = false;
  @override
  void initState() {
    widget.profileVideoStudyType == ProfileVideoStudyType.video
        ? AppPreferences.getShownFirstProfileVideoUploadMessage()
            .then((bool hasShown) => _shownFirstProfileVideoStudyUploadMessage = hasShown)
        : AppPreferences.getShownFirstProfileStudyUploadMessage()
            .then((bool hasShown) => _shownFirstProfileVideoStudyUploadMessage = hasShown);
    checklistItemsLeft = widget.userInfo!.checklist!.getFalseCount() > 0;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return UploadButton(
      onTap: () => checklistItemsLeft
          ? AppMethods.showToast(context, message: AppLanguage.checklistIncomplete)
          : _getAndUploadVideoStudy(context),
      isAttached: widget.profileVideoStudyType != ProfileVideoStudyType.study,
      icon: Icon(
              Icons.create_sharp,
              color: AppColors.white,
              size: widget.createIconSize,
        ),
    );
  }

  _getAndUploadVideoStudy(BuildContext context) {
    bool isVideo = widget.profileVideoStudyType == ProfileVideoStudyType.video;
    if (isVideo) {
      SlidingPopUp.slidingPopUpBottom(
        context,
        height: SlidingPopUpHeight.medium,
        title: AppLanguage.uploadVideo,
        child: ProfileVideoDialogContent(
            onDone: (Video video) => widget.onVideoStudyUpload(video, false),
            userInfo: widget.userInfo,
        ),
      );
    } else {
      SlidingPopUp.slidingPopUpBottom(context,
          height: SlidingPopUpHeight.almostFull,
          title: AppLanguage.newStudy,
          child: StudyPostEditView(
            upsert: (StudyPost post, bool imageChanged) =>
                widget.onVideoStudyUpload(post, imageChanged),
            userInfo: widget.userInfo,
            allUserStudys: widget.allUserStudys!,
            userFavedStudys: widget.userFavedStudys!,
            isProgram: widget.isProgram,
            ),
      );
    }
    if (!_shownFirstProfileVideoStudyUploadMessage) {
      AppDialog.messageDialog(context,
          message: isVideo
              ? AppLanguage.uploadVideoFirstTimeInProfileMessage
              : AppLanguage.uploadStudyFirstTimeInProfileMessage);
      AppPreferences.setShownFirstProfileVideoUploadMessage(true);
      setState(() => _shownFirstProfileVideoStudyUploadMessage = true);
    }
  }
}
