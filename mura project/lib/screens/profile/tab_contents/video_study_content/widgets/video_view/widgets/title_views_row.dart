import 'package:flutter/material.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';

class VideoViewTitleViewsRow extends StatelessWidget {
  const VideoViewTitleViewsRow({
    super.key,
    required this.video
  });

  final Video video;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      width: MediaQuery.of(context).size.width,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: TextDisplay(
                text: video.title.isEmpty ? AppLanguage.noTitle : video.title,
                fontWeight: FontWeight.bold,
                      fontSize: FontSize.large,
                overflow: TextOverflow.ellipsis,
              )
            )
          ),
          sp.Space(),
          TextDisplay(text: "${video.views.thousandsRoundedtoHundredths} ${AppLanguage.views.toLowerCase()}")
        ],
      )
    );
  }
}