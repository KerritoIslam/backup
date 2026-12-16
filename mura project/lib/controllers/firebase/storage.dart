import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/bna_images.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class Storage {
  static const imageRoot = "user-images";
  static const videoRoot = "user-videos";
  static const audioRoot = "user-audio";
  static const documentRoot = "user-documents";

  static const profileMainFolder = "profile";
  static const studyMainFolder = "study";
  static const chatImagesFolder = "chat_images";
  static const chatAudioFolder = "chat_audio";
  static const chatDocumentFolder = "chat_document";

  static const avatarSubFolder = "avatar";
  static const providerVideoSubfolder = "provider_videos";
  static const villageImagesSubFolder = "village_images";
  static const introVideoSubFolder = "intro_video";
  static const thumbnailSubFolder = "thumbnails";
  static const programCoverPhotoSubFolder = "program_cover_photos";
  static const checklistImageSubfolder = "checklist_images";
  static const listImageSubfolder = "list_images";

  static Future<String?> uploadProgramCoverPhoto(
          {required String userId, required String programId, required String filename}) =>
      uploadFile(
          rootFolder: imageRoot,
          mainFolder: profileMainFolder,
          subFolder: programCoverPhotoSubFolder,
          targetFilename: "$userId/$programId",
          sourceFileName: filename,
          imageQuality: 10);

  static Future<String?> uploadVideoThumbnail(
          {required String userId, required String videoId, required String filename}) =>
      uploadFile(
          rootFolder: imageRoot,
          mainFolder: profileMainFolder,
          subFolder: thumbnailSubFolder,
          targetFilename: "$userId/$videoId",
          sourceFileName: filename,
          imageQuality: 30);

  static Future<String?> uploadUserAvatar({required String userId, required String filename}) =>
      uploadFile(
          rootFolder: imageRoot,
          mainFolder: profileMainFolder,
          subFolder: avatarSubFolder,
          targetFilename: userId,
          sourceFileName: filename,
          imageQuality: 15);

  static Future<String?> uploadStudyPostAvatar(
          {required String userId, required String filename, required String postId}) =>
      uploadFile(
          rootFolder: imageRoot,
          mainFolder: profileMainFolder,
          subFolder: avatarSubFolder,
          targetFilename: "$userId/post_$postId",
          sourceFileName: filename,
          imageQuality: 20);

  static Future<String?> uploadProfileVideo(
          {required String userId, required String filename, required String postId}) =>
      uploadFile(
          rootFolder: videoRoot,
          mainFolder: profileMainFolder,
          subFolder: providerVideoSubfolder,
          targetFilename: "$userId/video_$postId",
          sourceFileName: filename);
  
  static Future<String?> uploadChecklistImage(
          {required String userId, required String filename}) =>
      uploadFile(
          rootFolder: imageRoot,
          mainFolder: studyMainFolder,
          subFolder: checklistImageSubfolder,
          targetFilename: "$userId/checklist_image_${DateTime.now().toUtc().forID}",
          sourceFileName: filename,
          imageQuality: 30);

    static Future<String?> uploadListImage(
          {required String userId, required String filename}) =>
      uploadFile(
          rootFolder: imageRoot,
          mainFolder: studyMainFolder,
          subFolder: listImageSubfolder,
          targetFilename: "$userId/list_image_${DateTime.now().toUtc().forID}",
          sourceFileName: filename,
          imageQuality: 30);

  static Future<List<Map<String, dynamic>>> uploadVillageMedia(
      {required String userId, required List<Map<String, dynamic>> media}) async {
    List<Map<String, dynamic>> mediaUrls = [];
    for (Map<String, dynamic> medium in media) {
      final now = TimeStamp.now();

      final Map<String, dynamic> mediaUrl = {};
      mediaUrl[AppConstants.type] = medium[AppConstants.type];

      switch (medium[AppConstants.type]) {
        case AppConstants.image:
          final imageUrl = await uploadFile(
              rootFolder: imageRoot,
              mainFolder: profileMainFolder,
              subFolder: villageImagesSubFolder,
              targetFilename: "$userId/villagepost_${now.forID}",
              sourceFileName: medium[AppConstants.source],
              imageQuality: 50,
            );
          if (imageUrl != null) {
            mediaUrl[AppConstants.source] = imageUrl;
            mediaUrls.add(mediaUrl);
          }
          {}
          break;
        case AppConstants.video:
          final videoUrl = await uploadFile(
            rootFolder: videoRoot,
            mainFolder: profileMainFolder,
            subFolder: villageImagesSubFolder,
            targetFilename: "$userId/villagepost_${now.forID}",
            sourceFileName: medium[AppConstants.source],
          );
          if (videoUrl != null) {
            mediaUrl[AppConstants.source] = videoUrl;
            mediaUrls.add(mediaUrl);
          }
          {}
          break;
        case AppConstants.beforeAfter:
          BnaImages bnaImages = BnaImages.fromMap(medium[AppConstants.bna]);
          final beforeUrl = await uploadFile(
            rootFolder: imageRoot,
            mainFolder: profileMainFolder,
            subFolder: villageImagesSubFolder,
            targetFilename: "$userId/villagepost_${now.forID}_before_image",
            sourceFileName: bnaImages.beforeImage!,
            imageQuality: 50,
          );
          final afterUrl = await uploadFile(
            rootFolder: imageRoot,
            mainFolder: profileMainFolder,
            subFolder: villageImagesSubFolder,
            targetFilename: "$userId/villagepost_${now.forID}_after_image",
            sourceFileName: bnaImages.afterImage!,
            imageQuality: 50,
          );
          if (beforeUrl != null && afterUrl != null) {
            BnaImages bnaObjectFinal = bnaImages;
            bnaObjectFinal.beforeImage = beforeUrl;
            bnaObjectFinal.afterImage = afterUrl;
            mediaUrl[AppConstants.bna] = bnaObjectFinal.toMap();
            mediaUrls.add(mediaUrl);
          }
          break;
      }
    }
    return mediaUrls;
  }

  static Future<String?> uploadChatImage(
          {required String userId, required String filename, required String chatId}) =>
      uploadFile(
          rootFolder: imageRoot,
          mainFolder: chatImagesFolder,
          subFolder: chatId,
          targetFilename: "$userId-$filename-${DateTime.now().toUtc().forID}",
          sourceFileName: filename,
          imageQuality: 50);

  static Future<String?> uploadChatDocument(
          {required String userId, required String filename, required String chatId}) =>
      uploadFile(
          rootFolder: documentRoot,
          mainFolder: chatDocumentFolder,
          subFolder: chatId,
          targetFilename: "$userId-$filename-${DateTime.now().toUtc().forID}",
          sourceFileName: filename);

  static Future<String?> uploadChatAudio(
          {required String userId, required String filename, required String chatId}) =>
      uploadFile(
          rootFolder: audioRoot,
          mainFolder: chatAudioFolder,
          subFolder: chatId,
          targetFilename: "$userId-$filename-${DateTime.now().toUtc().forID}",
          sourceFileName: filename);

  static Future<String?> uploadGroupChatAvatar(
          {required String filename, required String chatId}) =>
      uploadFile(
          rootFolder: imageRoot,
          mainFolder: chatImagesFolder,
          subFolder: avatarSubFolder,
          targetFilename: "$chatId-$filename-${DateTime.now().toUtc().forID}",
          sourceFileName: filename,
          imageQuality: 10);

  static Future<String?> uploadIntroVideo({required String userId, required String filename}) =>
      uploadFile(
          rootFolder: imageRoot,
          mainFolder: profileMainFolder,
          subFolder: introVideoSubFolder,
          targetFilename: userId,
          sourceFileName: filename);

  static Future<String?> uploadFile(
      {required String rootFolder,
      required String mainFolder,
      required String subFolder,
      required String targetFilename,
      required String sourceFileName,
      int? imageQuality,}) async {
    final destination = '$rootFolder/$mainFolder/$subFolder/$targetFilename';
    if(imageQuality != null) {
      final compressedImage = await compressImage(File(sourceFileName), imageQuality);
      if(compressedImage != null) sourceFileName = compressedImage.path;
    }
    try {
      final storageRef = FirebaseStorage.instance.ref();
      final ref = storageRef.child(destination);
      await ref.putFile(File(sourceFileName));
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('error occured: ${e.toString()}');
      return null;
    }
  }


  
static Future<void> deleteFile({required String? url}) async {
    if(url == null || url.isEmpty) return;
    try {
      final ref = FirebaseStorage.instance.refFromURL(url);
      await ref.delete();
    } catch (e) {
      debugPrint('Error deleting file: ${e.toString()}');
    }
  }
}

Future<File?> compressImage(File file, int quality) async { // Quality -> 0-100
  try {
    final filePath = file.absolute.path;
    final lastIndex = filePath.lastIndexOf(RegExp(r'\.(jp|png|heif|heic|JP|PNG|HEIF|HEIC)'));
    final splitted = filePath.substring(0, (lastIndex));
    final outPath = "${splitted}_out${filePath.substring(lastIndex)}";
    var result = await FlutterImageCompress.compressAndGetFile(
      format: getCompressFormat(filePath),
      file.absolute.path, outPath,
      quality: quality,
    );
    if(result == null) return null;
    return File(result.path);
  } catch (e) {
    debugPrint('Compression Error: $e');
    return null;
  }
}

CompressFormat getCompressFormat(String path) {
  path = path.toLowerCase();
  if(path.endsWith('.png')) {
    return CompressFormat.png;
  } else if(path.endsWith('.heif') || path.endsWith('.heic')) {
    return CompressFormat.heic;
  } else {
    return CompressFormat.jpeg;
  }
}
