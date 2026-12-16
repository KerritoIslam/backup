import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/bna_images.dart';
import 'package:mura/objects/track_data.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/village/widgets/village_post_input/widgets/bna/widgets/bnaview.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/page_position_circles.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/video_player/video_player.dart';
import 'package:video_player/video_player.dart';
import 'package:mura/screens/track/widgets/bottom_tray.dart';

class VillageMedia extends StatefulWidget {
  const VillageMedia(
      {super.key,
      required this.media,
      this.trackData,
      required this.currentUserInfo,
      this.isGrid = false, required this.isSend});
  final List<Map<String, dynamic>> media;
  final TrackData? trackData;
  final UserInfo currentUserInfo;
  final bool isGrid;
  final bool isSend;

  @override
  State<VillageMedia> createState() => _VillageMediaState();
}

class _VillageMediaState extends State<VillageMedia> {
  BottomTrayPosition _bottomTrayPosition = BottomTrayPosition.off;
  final List<Completer<ui.Image>?> _completers = [];
  final List<VideoPlayerController?> _videoControllers = [];
  late Image _image;
  double _aspect = AppConstants.verticalVillageAspectRatio;
  int _pageIndex = 0;

  @override
  void initState() {
    for (int x = 0; x < widget.media.length; x++) {
      Map<String, dynamic> mediaMap = widget.media[x];
      Completer<ui.Image> completer = Completer<ui.Image>();
      _completers.add(completer);
      if (mediaMap[AppConstants.type] == AppConstants.image) {
        _image = Image.network(mediaMap[AppConstants.source]);
        _image.image.resolve(ImageConfiguration()).addListener(
            ImageStreamListener((ImageInfo info, bool _) =>
                _completers[x]!.complete(info.image)));
        _videoControllers.add(null);
      } else if (widget.media[x][AppConstants.type] == AppConstants.video) {
        _videoControllers.add(
            VideoPlayerController.networkUrl(Uri.parse(mediaMap[AppConstants.source]))
              ..initialize());
        _completers.add(null);
      }
    }
    super.initState();
  }

  @override
  void dispose() {
    for (VideoPlayerController? control in _videoControllers) {
      control?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = width * _aspect;
    return Stack(children: [
      Container(
        color: Colors.transparent,
        padding: widget.isGrid
            ? EdgeInsets.zero
            : EdgeInsets.only(bottom: Dimensions.SMALLER_SPACE),
        height: widget.isGrid ? width : height,
        width: widget.isGrid ? width / 2 : width,
        child: PageView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: widget.media.length,
            onPageChanged: (int page) => setState(() => _pageIndex = page),
            itemBuilder: (BuildContext context, int index) {
              final medium = widget.media[index];
              final mediumType = medium[AppConstants.type];
              bool isInMultiMedia = widget.media.length > 1;
              double individualAspect = AppConstants.verticalVillageAspectRatio;
              switch (mediumType) {
                case AppConstants.image:
                  return _imageFuture(
                      index: index,
                      width: width,
                      height: height,
                      individualAspect: individualAspect,
                      medium: medium,
                      isInMultiMedia: isInMultiMedia);
                case AppConstants.video:
                  return _videoFuture(
                      index: index,
                      width: width,
                      height: height,
                      individualAspect: individualAspect,
                      medium: medium,
                      isInMultiMedia: isInMultiMedia);
                case AppConstants.beforeAfter:
                default:
                  return _bnaDisplay(
                      medium: medium, height: height, width: width);
              }
            }),
      ),
      if (widget.media.length > 1)
        Positioned(
            bottom: MediaQuery.of(context).size.height * .01,
            child: PagePositionCircles(
                numCircles: widget.media.length,
                index: _pageIndex,
                circleSize: 15,
                circleColor: AppColors.white)),
    ]);
  }

  Widget _imageFuture(
          {required int index,
          required double width,
          required double height,
          required double individualAspect,
          required dynamic medium,
          bool fullScreen = false,
          bool isInMultiMedia = false}) =>
      FutureBuilder<ui.Image>(
          future: _completers[index]!.future,
          builder: (BuildContext context, AsyncSnapshot<ui.Image> snapshot) {
            if (!snapshot.hasData) {
              return SizedBox(width: width, child: LoadingIndicator());
            } else {
              int? imageHeight = snapshot.data!.height;
              int? imageWidth = snapshot.data!.width;
              if (imageHeight < imageWidth) {
                if (widget.media.length == 1) {
                  _aspect = AppConstants.horizontalVillageAspectRatio;
                }
                individualAspect = AppConstants.horizontalVillageAspectRatio;
                height = MediaQuery.of(context).size.width * individualAspect;
              } else {
                height = MediaQuery.of(context).size.width *
                    AppConstants.verticalVillageAspectRatio;
              }
              return _imageDisplay(
                  height: height,
                  width: width,
                  medium: medium,
                  fullScreen: fullScreen,
                  individualAspect: individualAspect,
                  isInMultiMedia: isInMultiMedia);
            }
          });

  Widget _videoFuture(
      {required int index,
      required double width,
      required double height,
      required double individualAspect,
      required dynamic medium,
      bool fullScreen = false,
      bool isInMultiMedia = false}) {
    VideoPlayerController? currController = _videoControllers[index];
    if (currController != null) {
      double? vidHeight = currController.value.size.height;
      double? vidWidth = currController.value.size.width;
      if (vidHeight < vidWidth) {
        if (widget.media.length == 1) {
          _aspect = AppConstants.horizontalVillageAspectRatio;
        }
        individualAspect = AppConstants.horizontalVillageAspectRatio;
        height = MediaQuery.of(context).size.width / individualAspect;
      } else {
        height = MediaQuery.of(context).size.width *
            AppConstants.verticalVillageAspectRatio;
      }
      double fullHeight = MediaQuery.of(context).size.width * _aspect;
      return SizedBox(
        height: fullHeight,
        child: _videoPlayer(
          medium: medium,
          height: height,
          width: width,
          fullScreen: fullScreen,
          individualAspect: individualAspect,
          onDoubleTap: () => !isInMultiMedia
              ? _onDoubleTap(true)
              : _onDoubleTap(true),
        ),
      );
    } else {
      return SizedBox(width: width, child: LoadingIndicator());
    }
  }

  Widget _bnaDisplay(
      {required dynamic medium,
      required double height,
      required double width}) {
    BnaImages bnaImages = BnaImages.fromMap(medium[AppConstants.bna]);
    return TappableContainer(
      height: height,
      width: width,
      child: BnaViewer(
        bnaImages: bnaImages,
        isPosted: true,
        onDoubleTap: () => AppDialog.glassDialog(context,
            fullScreen: true,
            useSafeArea: false, 
            roundBottom: false,
            roundTop: false,
            content: BnaViewer(
                bnaImages: bnaImages, isPosted: true, isFullScreen: true)),
      ),
    );
  }

  Widget _imageDisplay(
      {required double height,
      required double width,
      required medium,
      bool fullScreen = false,
      required double individualAspect,
      bool isInMultiMedia = false}) {
    return TappableContainer(
        height: height,
        width: width,
        color: AppColors.black,
        child: AspectRatio(
          aspectRatio: widget.media.length > 1
              ? individualAspect
              : AppConstants.verticalVillageAspectRatio,
          child: FittedBox(
              clipBehavior: Clip.hardEdge,
              fit: widget.isGrid
                  ? BoxFit.fill
                  : fullScreen ||
                          individualAspect ==
                              AppConstants.horizontalVillageAspectRatio
                      ? BoxFit.contain
                      : BoxFit.cover,
              child: RotatedBox(
                  quarterTurns: fullScreen &&
                          widget.media.length == 1 &&
                          individualAspect ==
                              AppConstants.horizontalVillageAspectRatio
                      ? 1
                      : 0,
                  child: !widget.isSend
                      ? Image.file(File(medium[AppConstants.source]))
                      : Image.network(medium[AppConstants.source],
                      fit: BoxFit.fill))),
        ),
        onDoubleTap: () => fullScreen
            ? Navigator.pop(context)
            : !isInMultiMedia
                ? _onDoubleTap(true)
                : _onDoubleTap(true));
  }

  Widget _videoPlayer(
      {required medium,
      required double height,
      required double width,
      VoidCallback? onDoubleTap,
      bool fullScreen = false,
      required double individualAspect}) {
    return SizedBox(
        height: height,
        width: width,
        child: RotatedBox(
            quarterTurns: fullScreen &&
                    widget.media.length == 1 &&
                    individualAspect ==
                        AppConstants.horizontalVillageAspectRatio
                ? 1
                : 0,
            child: AspectRatio(
                aspectRatio: widget.media.length > 1
                    ? individualAspect
                    : AppConstants.verticalVillageAspectRatio,
                child: AppVideoPlayer(
                  currentUserInfo: widget.currentUserInfo,
                  sourceUrl: medium[AppConstants.source],
                  videoSource: !widget.isSend
                    ? MediaSourceType.file
                    : MediaSourceType.web,
                  height: height,
                  width: width,
                  isVillage: true,
                  onDoubleTap: onDoubleTap,
                  fullScreen: fullScreen,
                ))));
  }
  Widget get _trackBottomTray {
    return Positioned(
        bottom: 0,
        child: TrackBottomTray(
            userId: widget.currentUserInfo.userId,
            bottomTrayPosition: _bottomTrayPosition,
            onSlideDown: () =>
                setState(() => _bottomTrayPosition = BottomTrayPosition.mid),
            onSlideUp: () =>
                setState(() => _bottomTrayPosition = BottomTrayPosition.top),
            onTap: () => setState(() => _bottomTrayPosition =
                _bottomTrayPosition == BottomTrayPosition.mid
                    ? BottomTrayPosition.top
                    : BottomTrayPosition.mid),
            isBcast: true,
            trackData: widget.trackData));
  }

  _onDoubleTap(bool fullScreen) =>
      AppDialog.glassDialog(context,
          content: ParallaxEffect(widget.media), fullScreen: fullScreen);
}

class ParallaxEffect extends StatefulWidget {
  const ParallaxEffect(this.media, {super.key});
  final List<Map<String, dynamic>> media;
  @override
  State<ParallaxEffect> createState() => _ParallaxEffectState();
}

class _ParallaxEffectState extends State<ParallaxEffect> {
  final pageController = PageController(viewportFraction: 0.9);
  double pageOffset = 0.0;

  @override
  initState() {
    super.initState();
    pageController.addListener(() {
      setState(() {
        pageOffset = pageController.page!.toDouble();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
        controller: pageController,
        itemCount: widget.media.length,
        itemBuilder: (context, index) {
          return TappableContainer(
            onDoubleTap: () => Navigator.pop(context),
            margin: EdgeInsets.only(
                top: Dimensions.XLARGE_MARGIN,
                bottom: Dimensions.XLARGE_MARGIN,
                left: index == 0 ? 0 : Dimensions.SLIM_MARGIN,
                right: index == widget.media.length - 1
                    ? 0
                    : Dimensions.SLIM_MARGIN),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(Dimensions.NORMAL_CARD_ROUNDING),
              color: Colors.transparent,
            ),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  widget.media[index][AppConstants.source],
                  fit: BoxFit.cover,
                  alignment: Alignment(index - pageOffset.abs(), 0),
                )),
          );
        });
  }
}
