import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mura/main.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:wechat_camera_picker/wechat_camera_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
class AppMethods {
  static Future<File?> importPdfFile() async {
    final pickedFile = await FilePicker.platform
        .pickFiles(allowedExtensions: ["pdf"], type: FileType.custom);
    return pickedFile?.files.single.path == null
        ? null
        : File(pickedFile!.files.single.path!);
  }

  static Future<File?> importImage({ImageSource source = ImageSource.gallery}) {
    if (source == ImageSource.camera) {
      return takeImage();
    } else {
      return importGalleryImage();
    }
  }

  static Future<File?> importGalleryImage() async {
    try {
      final pickedFile = await FilePicker.platform.pickFiles(
          allowedExtensions: ["jpg", "jpeg", "png", "heic", "heif"],
          type: FileType.custom);
      return pickedFile == null ? null : File(pickedFile.files.single.path!);
    } catch (e) {
      debugPrint('File picker error: $e');
      return null;
    }
  }

  static Future<File?> importCameraImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    return pickedFile == null ? null : File(pickedFile.path);
  }

  static Future<List<XFile>?> importGalleryImages() async {
    try {
      List<XFile> imageFileList = [];
      final filePickerResult = await FilePicker.platform.pickFiles(
          allowedExtensions: ["jpg", "jpeg", "png", "heic", "heif"],
          allowMultiple: true,
          type: FileType.custom);
      final List<XFile> selectedImages =
          filePickerResult?.files.map((file) => XFile(file.path!)).toList() ??
              [];
      if (selectedImages.isNotEmpty) {
        imageFileList.addAll(selectedImages);
      }
      return imageFileList;
    } catch (e) {
      debugPrint('File picker error: $e');
      return null;
    }
  }

  static Future<File?> takeImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    return pickedFile == null ? null : File(pickedFile.path);
  }

  static Future<File?> importVideo({ImageSource source = ImageSource.gallery}) {
    if (source == ImageSource.camera) {
      return takeVideo();
    } else {
      return importGalleryVideo();
    }
  }

  static Future<File?> importGalleryVideo(
      {BuildContext? context, int? timeLimitInMin}) async {
    if (timeLimitInMin != null && context != null) {
      final List<AssetEntity>? results = await AssetPicker.pickAssets(
        context,
        pickerConfig: AssetPickerConfig(
            requestType: RequestType.video,
            maxAssets: 1,
            filterOptions: FilterOptionGroup(
                videoOption: FilterOption(
                    durationConstraint: DurationConstraint(
                        max: Duration(minutes: timeLimitInMin))))),
      );
      if (results != null && results.length == 1) {
        return await results[0].file;
      }
    } else {
      final picker = ImagePicker();
      final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
      return pickedFile == null ? null : File(pickedFile.path);
    }
    return null;
  }

  static Future<File?> takeVideo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickVideo(source: ImageSource.camera);
    return pickedFile == null ? null : File(pickedFile.path);
  }

  static Future<Map<String, List<File?>>> importGalleryPhotosVideos(
      BuildContext context,
      {bool isProfile = false,
      RequestType requestType = RequestType.all}) async {
    final List<AssetEntity>? results = await AssetPicker.pickAssets(
      context,
      pickerConfig: AssetPickerConfig(
          requestType: requestType,
          maxAssets: 5,
          filterOptions: FilterOptionGroup(
              videoOption: FilterOption(
                  durationConstraint: DurationConstraint(
                      max: Duration(
                          minutes: isProfile
                              ? AppConstants.maxVideoLengthInMinsProfile
                              : AppConstants.maxVideoLengthInMinsVillage))))),
    );
    Map<String, List<File?>> photosVideos = {
      AppConstants.videos: [],
      AppConstants.photos: []
    };
    if (results != null) {
      for (AssetEntity entity in results) {
        if (entity.type == AssetType.video) {
          photosVideos[AppConstants.videos]!.add(await entity.file);
        }
        if (entity.type == AssetType.image) {
          photosVideos[AppConstants.photos]!.add(await entity.file);
        }
      }
    }
    return photosVideos;
  }

  static Future<AssetEntity?> takePhotoOrVideo(BuildContext context,
      {bool isProfile = false}) async {
    final AssetEntity? entity = await CameraPicker.pickFromCamera(
      context,
      pickerConfig: CameraPickerConfig(
        enableRecording: true,
        maximumRecordingDuration: Duration(
            minutes: isProfile
                ? AppConstants.maxVideoLengthInMinsProfile
                : AppConstants.maxVideoLengthInMinsVillage),
        textDelegate: EnglishCameraPickerTextDelegate(),
      ),
    );
    return entity;
  }

  static showToast(BuildContext context, {required String message, int displaySeconds = 2}) {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return;

    ScaffoldMessenger.of(ctx).hideCurrentSnackBar(); // optional
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(content: Text(message)),
    );

    showAboutDialog(context: context, 
      applicationName: AppLanguage.muraChatTitle,
      children: [
        TextDisplay(
          text: message,
          fontSize: FontSize.normal,
          fontColor: FontColor.hintText,
          fontWeight: FontWeight.w600,
        ),
      ]);
    // final newcontext = context.mounted ? context : MyApp.navKey.currentContext;

    // if (newcontext!.mounted) {
    //   final scaffold = ScaffoldMessenger.of(newcontext);
    //   // scaffold.hideCurrentSnackBar();
    //   scaffold.showSnackBar(
    //     SnackBar(
    //       content: Text(message),
    //       duration: Duration(
    //         seconds: displaySeconds,
    //       ),
    //     ),
    //   );
    // }
    
    // final ctx = navigatorKey.currentContext;
    // if (ctx == null) return;

    // ScaffoldMessenger.of(ctx).hideCurrentSnackBar(); // optional
    // ScaffoldMessenger.of(ctx).showSnackBar(
    //   SnackBar(content: Text(message)),
    // );
  }

  static titleStringFromConstant(String titleConstant) {
    switch (titleConstant) {
      case AppConstants.drTitle:
        return AppLanguage.drTitle;
      case AppConstants.coachTitle:
        return AppLanguage.coachTitle;
      case AppConstants.senseiTitle:
        return AppLanguage.senseiTitle;
      case AppConstants.chefTitle:
        return AppLanguage.chefTitle;
      case AppConstants.professorTitle:
        return AppLanguage.professorTitle;
      default:
        return "";
    }
  }

  static abbreviatedTitleStringFromConstant(String titleConstant){
    switch (titleConstant) {
      case AppConstants.drTitle:
        return AppLanguage.drTitleAbbreviated;
      case AppConstants.coachTitle:
        return AppLanguage.coachTitleAbbreviated;
      case AppConstants.senseiTitle:
        return AppLanguage.senseiTitleAbbreviated;
      case AppConstants.chefTitle:
        return AppLanguage.chefAbbreviated;
      case AppConstants.professorTitle:
        return AppLanguage.professorAbbreviated;
      default:
        return "";
    }
  }

  static Future<void> wrapActionInPopUpLoadingScreen(
      BuildContext context, Function() action,
      {List<String>? infoMessages, Duration? period}) async {
    AppDialog.loadingDialog(context,
        infoMessages: infoMessages, period: period);
    await action.call();
    Navigator.pop(context);
  }

  static formatTextColor({
    required String text,
    required Color color,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    String? fontFamily,
    double? height,
  }) {
    return TextSpan(
      text: text,
      style: TextStyle(
        color: color,
        fontWeight: fontWeight,
        fontSize: fontSize,
        fontStyle: fontStyle,
        fontFamily: fontFamily,
        height: height,
      )
    );
  }

  static displayHealthCardPreferences ({
    required VoidCallback onTap, 
    required String text, 
    required bool isVisible
    }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: Dimensions.XXSMALL_FONT, horizontal: 4),
        child: Row(
          children: [
            GestureDetector(
              onTap: onTap,
              child: Icon(
                isVisible ? Icons.visibility : Icons.visibility_off
              )
            ),
            Space(spacing: Spacing.normal),
            TextDisplay(
              text: text
              )
          ],
        ),
      ),
    );
  }
}
