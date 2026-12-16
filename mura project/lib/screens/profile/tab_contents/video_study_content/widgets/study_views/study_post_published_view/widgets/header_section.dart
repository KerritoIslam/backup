import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/avatar.dart';

class StudyPublishedViewHeaderSection extends StatelessWidget {
  const StudyPublishedViewHeaderSection({
    super.key,
    required this.post,
  });

  final StudyPost post;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * .25,
      decoration: BoxDecoration(
        color: AppColors.mainAccent,
      ),
      child: Avatar(
        width: double.infinity,
        height: double.infinity,
        sourceUrl: post.avatar ?? "",
        imageSource: MediaSourceType.web,
        shouldRound: false,
      ),
    );
  }
}
