import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/tappables/tappable_image.dart';
import 'package:mura/widgets/video_player/widgets/lock_icon_on_tap_dialog.dart';

/// programsList: programsList of the videoStudy.author
class VideoStudyLockIcon extends StatelessWidget {
  const VideoStudyLockIcon({
    super.key,
    this.programsList,
    required this.currentUserInfo,
    this.isStudy = false,
    required this.videoStudyId,
    this.isProgram = false,
  });

  final List<Program>? programsList;
  final UserInfo currentUserInfo;
  final bool isStudy;
  final String videoStudyId;
  final bool isProgram;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TappableImage(
        assetPath: Assets.lock,
        height: MediaQuery.of(context).size.height * .2,
        onTap: isProgram ? () => AppMethods.showToast(context, message: AppLanguage.mustCompleteFEToView) : () => programsList != null
          ? AppDialog.glassDialog(
            context,
            content: VideoStudyLockIconOnTapDialog(
              programsList: programsList!,
              currentUserInfo: currentUserInfo,
              isStudy: isStudy,
                    videoStudyId: videoStudyId,
                    checklist: currentUserInfo.checklist!,
            )
          )
          : null,
      )
    );
  }
}