import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/widgets/avatar.dart';
import 'dart:io';

class ProfileVideoUploadThumbnail extends StatelessWidget {
  const ProfileVideoUploadThumbnail({
    super.key,
    required this.imagePath,
    required this.onChanged,
    required this.type,
    required this.videoId
  });

  final String imagePath;
  final Function(String?, File) onChanged;
  final MediaSourceType type;
  final String videoId;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    return Avatar(
      sourceUrl: imagePath,
      imageSource: type,
      height: MediaQuery.of(context).size.height * .05,
      width: MediaQuery.of(context).size.height * .07,
      onTap: () async {
        final videoFile = await AppMethods.importVideo();
        if (videoFile != null) {
          Storage.uploadProfileVideo(
              userId: userModel.userId,
            postId: videoId,
            filename: videoFile.path,
          ).then((String? downloadUrl) => onChanged(downloadUrl, videoFile));
        }
      },
    );
  }
}