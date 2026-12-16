import 'package:flutter/material.dart';
import 'package:youtube_shorts/youtube_shorts.dart';

class ShortsByVideoUrlDisplay extends StatefulWidget {
  final List<String> ids;
  final bool seeHorizontalVideos;
  const ShortsByVideoUrlDisplay({
    super.key,
    required this.ids,
    required this.seeHorizontalVideos,
  });

  @override
  State<ShortsByVideoUrlDisplay> createState() => _ShortsByVideoStateUrlDisplay();
}

class _ShortsByVideoStateUrlDisplay extends State<ShortsByVideoUrlDisplay> {
  late final ShortsController controller;

  @override
  void initState() {
    super.initState();
    controller = ShortsController(
      youtubeVideoSourceController: VideosSourceController.fromUrlList(
        videoIds: widget.ids,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.seeHorizontalVideos) {
      return Scaffold(
        body: Center(
          child: YoutubeShortsHorizontalStoriesSection(
            shortsPreviewHeight: 295,
            controller: controller,
          ),
        ),
      );
    } else {
      return YoutubeShortsPage(
        controller: controller,
        overlayWidgetBuilder: (
          int index,
          PageController pageController,
          VideoController videoController,
          Video videoData,
          MuxedStreamInfo hostedVideoUrl,
        ) {
          return Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 100, left: 16),
              child: CircleAvatar(
                child: Text('$index'),
              ),
            ),
          );
        },
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
