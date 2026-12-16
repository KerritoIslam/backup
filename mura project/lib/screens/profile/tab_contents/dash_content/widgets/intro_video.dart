import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/youtube_video_player/youtube_video_player.dart';

class IntroVideo extends StatelessWidget {
  const IntroVideo(
      {super.key,
      required this.introVideo,
      required this.userInfo,
      required this.profileBelongsToUser});

  final String introVideo;
  final UserInfo userInfo;
  final bool profileBelongsToUser;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);

    return YTVideoPlayer(
        currentUserInfo: userInfo,
        sourceUrl: introVideo,
        height: MediaQuery.of(context).size.width * AppConstants.horizontalVillageAspectRatio,
        width: MediaQuery.of(context).size.width,
        introVideo: true,
        showIntroUploadOption: profileBelongsToUser,
        onChangeSource: (String videoPath) async {
          if (profileBelongsToUser && videoPath.isNotEmpty) {
            final downloadUrl =
                await Storage.uploadIntroVideo(userId: userInfo.userId, filename: videoPath);
            if (downloadUrl != null) {
              await database.updateDashIntroVideo(downloadUrl);
            }
          }
        });
  }
}
