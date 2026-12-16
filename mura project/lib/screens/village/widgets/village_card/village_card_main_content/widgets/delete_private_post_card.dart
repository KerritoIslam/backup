import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/text_display.dart';

class DeletedPrivateNonBroadcastPost extends StatelessWidget {
  const DeletedPrivateNonBroadcastPost({super.key, this.isPrivate = false, required this.type});

  final bool isPrivate;
  final BcastType type;

  @override
  Widget build(BuildContext context) {
    bool isVideo = type == BcastType.video;
    return GlassContainer(
      height: Dimensions.SIGNUP_INPUT_HEIGHT_SMALL,
      width: double.infinity,
      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      child: TextDisplay(
          text: (isPrivate)
              ? AppLanguage.originalVideoStudyisPrivate(isVideo)
              : AppLanguage.originalBcastDeleted(type),
          fontSize: FontSize.xlarge,
          fontWeight: FontWeight.bold,
          fontColor: FontColor.primary),
    );
  }
}
