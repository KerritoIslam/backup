import 'package:flutter/material.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/avatar.dart';

import '../../../../../../../../miscellaneous/constants/dimensions.dart';

class StudyEditViewAvatar extends StatelessWidget {
  const StudyEditViewAvatar(
      {super.key, required this.post, required this.changedImage, required this.onAvatarChange});

  final StudyPost post;
  final bool changedImage;
  final VoidCallback onAvatarChange;

  @override
  Widget build(BuildContext context) {
    return Avatar(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * Dimensions.SPU_TEXTBOX_INPUT_HEIGHT_FACTOR,
      sourceUrl: post.avatar ?? "",
      imageSource: changedImage ? MediaSourceType.file : MediaSourceType.web,
      onTap: onAvatarChange,
    );
  }
}
