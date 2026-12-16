import 'package:flutter/material.dart';
import 'package:mura/extensions/gradient.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class ProfileVideoDialogAttachVideoBox extends StatelessWidget {
  const ProfileVideoDialogAttachVideoBox(
      {super.key, required this.videoFilePath, required this.onVideoSelect});

  final String videoFilePath;
  final Function(String) onVideoSelect;

  @override
  Widget build(BuildContext context) {
    return TappableContainer(
      height: MediaQuery.of(context).size.height * .05,
      decoration: BoxDecoration(
          shape: BoxShape.rectangle,
          gradient: LinearGradientExtension.imageBoxGradient(Axis.horizontal),
          borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))),
      child: Center(
          child: TextDisplay(
        text: videoFilePath.isEmpty ? AppLanguage.attachVideo : AppLanguage.videoAttached,
        fontColor: FontColor.darker,
        fontSize: FontSize.xlarge,
      )),
      onTap: () async {
        final video = await AppMethods.importGalleryVideo(
            context: context, timeLimitInMin: AppConstants.maxVideoLengthInMinsProfile);
        if (video != null) {
          onVideoSelect(video.path);
        }
      },
    );
  }
}
