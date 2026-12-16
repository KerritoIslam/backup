import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:video_player/video_player.dart';
import 'package:wechat_camera_picker/wechat_camera_picker.dart';

enum MediaType { camera, gallery, images }

Future updateMedia(BuildContext context,
    {required MediaType mediaType, required Function(Map<String, dynamic>) addMedia}) async {
  switch (mediaType) {
    case MediaType.camera:
      final AssetEntity? entity = await AppMethods.takePhotoOrVideo(context);
      final File? file = await entity?.file;
      if (entity != null && file != null) {
        if (entity.type == AssetType.image) {
          addMedia({AppConstants.source: file.path, AppConstants.type: AppConstants.image});
        } else if (entity.type == AssetType.video) {
          addMedia({AppConstants.source: file.path, AppConstants.type: AppConstants.video});
        }
      }
      break;
    case MediaType.images:
      final Map<String, List<File?>> photoVideoFiles =
          await AppMethods.importGalleryPhotosVideos(context, requestType: RequestType.image);
      List<File?> photos = photoVideoFiles[AppConstants.photos]!;
      for (var image in photos) {
        if (image != null) {
          addMedia({AppConstants.source: image.path, AppConstants.type: AppConstants.image});
        }
      }
      break;
    case MediaType.gallery:
      final Map<String, List<File?>> photoVideoFiles =
          await AppMethods.importGalleryPhotosVideos(context);
      List<File?> photos = photoVideoFiles[AppConstants.photos]!;
      List<File?> videos = photoVideoFiles[AppConstants.videos]!;
      for (var image in photos) {
        if (image != null) {
          addMedia({AppConstants.source: image.path, AppConstants.type: AppConstants.image});
        }
      }
      for (var video in videos) {
        if (video != null) {
          late VideoPlayerController controller;
          controller = VideoPlayerController.file(video)
            ..initialize().then((_) {
              if (controller.value.duration > Duration(minutes: 3)) {
                AppDialog.messageDialog(context, message: AppLanguage.videoLength3MinWarning);
              } else {
                addMedia({AppConstants.source: video.path, AppConstants.type: AppConstants.video});
              }
            });
        }
      }
      break;
  }
}
