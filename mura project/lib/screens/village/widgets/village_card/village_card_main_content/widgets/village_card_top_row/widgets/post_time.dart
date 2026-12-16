import 'package:flutter/material.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/extensions/date_time.dart';

class PostTime extends StatelessWidget {
  const PostTime({super.key, required this.post, this.filterByDate});

  final VillagePost post;
  final Function(DateTime dateTime)? filterByDate;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => filterByDate?.call(post.datetime),
      child: TextDisplay(
          text: post.datetime.chatFormatted,
          textAlign: TextAlign.end,
          maxLines: 1,
          fontWeight: FontWeight.w600,
          fontSize: FontSize.small,
          fontColor: FontColor.feint,
          overflow: TextOverflow.ellipsis),
    );
  }
}
