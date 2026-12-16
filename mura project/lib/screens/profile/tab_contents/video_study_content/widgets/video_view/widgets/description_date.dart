import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';

class VideoViewDescriptionDate extends StatefulWidget {
  const VideoViewDescriptionDate({super.key, required this.video, this.bcast = false});

  final Video video;
  final bool bcast;

  @override
  State<VideoViewDescriptionDate> createState() => _VideoViewDescriptionDateState();
}

class _VideoViewDescriptionDateState extends State<VideoViewDescriptionDate> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
            child: Divider(
              color: AppColors.white,
              thickness: 1,
            ),
          ),
          if (_expanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 8.0, 0, 0),
              child: Container(
                color: AppColors.white,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (!widget.bcast)
                      TextDisplay(
                        text: '${AppLanguage.uploaded} ${widget.video.datetime!.chatFormatted}',
                        fontSize: FontSize.small,
                      ),
                    TextDisplay(
                      text: widget.video.description,
                      fontSize: FontSize.normal,
                    )
                  ]),
                ),
              ),
            )
          ],
          Positioned(
            top: -12,
            left: (MediaQuery.of(context).size.width / 2.35),
            child: TappableIcon(
              _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
              color: _expanded ? AppColors.black : AppColors.white,
              size: 40,
              onTap: () => setState(
                () {
                  _expanded = !_expanded;
                },
              ),
            ),
          ),
        ],
      ),
    ]);
  }
}
