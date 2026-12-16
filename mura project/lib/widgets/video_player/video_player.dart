import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/recent_read_view.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/video_view/widgets/title_views_row.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/show_more_text_by_line.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/video_player/widgets/intro_video_camera_upload.dart';
import 'package:mura/widgets/video_player/widgets/lock_icon.dart';
import 'package:mura/widgets/video_player/widgets/mute_icon.dart';
import 'package:mura/widgets/video_player/widgets/play_pause_icon.dart';
import 'package:mura/widgets/video_player/widgets/reverse_forward_icon.dart';
import 'package:perfect_volume_control/perfect_volume_control.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class AppVideoPlayer extends StatefulWidget {
  const AppVideoPlayer(
      {super.key,
      required this.sourceUrl,
      required this.height,
      required this.width,
      this.videoSource = MediaSourceType.web,
      this.onChangeSource,
      this.ellipseChild,
      this.isVillage = false,
      this.onDoubleTap,
      this.fullScreen = false,
      this.onAddView,
      this.video,
      this.introVideo = false,
      this.showIntroUploadOption = false,
      this.isLocked = false,
      this.iconRow,
      this.gridView = false,
      this.rebuild = false,
      this.afterRebuild,
      this.programsList,
      required this.currentUserInfo});

  final double height;
  final double width;
  final MediaSourceType videoSource;
  final String sourceUrl;
  final Function? onChangeSource;
  final Widget? ellipseChild;
  final bool isVillage;
  final VoidCallback? onDoubleTap;
  final bool fullScreen;
  final VoidCallback? onAddView;
  final Video? video;
  final bool introVideo;
  final bool showIntroUploadOption;
  final bool isLocked;
  final Widget? iconRow;
  final bool gridView;
  final bool rebuild;
  final VoidCallback? afterRebuild;
  final List<Program>? programsList;
  final UserInfo currentUserInfo;

  @override
  State<AppVideoPlayer> createState() => _AppVideoPlayerState();
}

class _AppVideoPlayerState extends State<AppVideoPlayer> {
  late VideoPlayerController? _controller;
  final Key _visibilityKey = Key(DateTime.now().forID);
  bool _loaded = false;
  bool _paused = true;
  bool _muted = true;
  bool _userPaused = false;
  bool _viewedByUser = false;
  bool _showingIcons = true;
  bool _isVisible = false;
  int _numberOfPlays = 0;

  @override
  void initState() {
    if (widget.sourceUrl.isNotEmpty) {
      if (widget.videoSource == MediaSourceType.file) {
        _controller = VideoPlayerController.file(File(widget.sourceUrl))
          ..initialize().then((_) => _doneLoading());
      } else if (widget.videoSource == MediaSourceType.asset) {
        _controller = VideoPlayerController.asset(widget.sourceUrl)
          ..initialize().then((_) => _doneLoading());
      } else {
        _controller = VideoPlayerController.networkUrl(Uri.parse(widget.sourceUrl))
          ..initialize().then((_) => _doneLoading());
      }
    } else {
      _controller = null;
      _loaded = true;
    }
    if (widget.introVideo && _controller != null) {
      _controller!.setVolume(0);
    }
    if (widget.gridView) {
      _showingIcons = false;
    }
    super.initState();
  }

  @override
  void dispose() {
    if (_controller != null) {
      _controller!.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.rebuild) {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.sourceUrl))
        ..initialize().then((_) => _doneLoading());
      widget.afterRebuild?.call();
    }
    return TappableContainer(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: AppColors.mainAccent,
        ),
        onTap: () => _videoOnTap(),
        onDoubleTap: () => widget.isLocked ? null : _onDoubleTap(),
        child: !_loaded
            ? LoadingIndicator()
            : widget.sourceUrl.isEmpty
                ? Icon(
                    Icons.camera_alt_rounded,
                    color: AppColors.white,
                  )
                : Stack(
                    children: [
                      if (_controller != null)
                        VisibilityDetector(
                            key: _visibilityKey,
                            onVisibilityChanged: (VisibilityInfo visibility) =>
                                _onVisibilityChanged(visibility),
                          child: !widget.fullScreen
                              ? widget.gridView
                                  ? ClipRRect(
                                  child: OverflowBox(
                                    maxHeight: double.infinity,
                                    maxWidth: double.infinity,
                                    child: FittedBox(
                                      fit: BoxFit.cover,
                                      alignment: Alignment.center,
                                      child: SizedBox(
                                          height: _controller!.value.aspectRatio < 1
                                                  ? widget.width / _controller!.value.aspectRatio
                                                  : widget.height,
                                          width: _controller!.value.aspectRatio < 1
                                              ? widget.width
                                              : widget.height * _controller!.value.aspectRatio,
                                          child: VideoPlayer(_controller!)),
                                    ),
                                  ),
                                    )
                                  : SizedBox(
                                      height: widget.height,
                                      width: widget.width,
                                      child: VideoPlayer(_controller!))
                              : Container(
                                  height: double.infinity,
                                  width: double.infinity,
                                  color: AppColors.black,
                                  child: Center(
                                    child: SizedBox(
                                        height: widget.height,
                                        width: widget.width,
                                        child: VideoPlayer(_controller!)),
                                  ),
                                ),
                        ),
                      if (_showingIcons && !widget.introVideo && !widget.isLocked) ...[
                        if (!_paused)
                          ReverseForwardIcon(
                              isVillage: widget.isVillage,
                              isForward: false,
                              videoWidth: widget.width,
                              onTap: () => _controller!.position.then(
                                  (value) => _controller!.seekTo(value! - Duration(seconds: 5)))),
                        PlayPauseIcon(
                          paused: _paused,
                          isVillage: widget.isVillage,
                          videoWidth: widget.width,
                          onTap: () {
                            if (_paused) {
                              _playVideo();
                            } else {
                              _pauseVideo();
                            }
                          },
                        ),
                        if (!_paused)
                          ReverseForwardIcon(
                              isVillage: widget.isVillage,
                              isForward: true,
                              videoWidth: widget.width,
                              onTap: () => _controller!.position.then(
                                  (value) => _controller!.seekTo(value! + Duration(seconds: 5))))
                      ],
                      if (widget.isLocked)
                        VideoStudyLockIcon(
                          programsList: widget.programsList,
                          currentUserInfo: widget.currentUserInfo,
                          videoStudyId: widget.video!.id!,
                        ),
                      if (_showingIcons && widget.introVideo)
                        MuteIcon(
                          muted: _muted,
                          onTap: () {
                            if (_muted) {
                              PerfectVolumeControl.getVolume()
                                  .then((value) => _controller!.setVolume(value));
                              setState(() => _muted = false);
                            } else {
                              _controller!.setVolume(0);
                              setState(() => _muted = true);
                            }
                          },
                        ),
                      if (widget.introVideo && widget.showIntroUploadOption)
                        IntroVideoCameraUpload(onTap: () => _pickVideo()),
                      if (widget.fullScreen && widget.video != null && _showingIcons)
                        Align(
                            alignment: Alignment.bottomCenter,
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              VideoProgressIndicator(
                                _controller!,
                                allowScrubbing: true,
                                padding: EdgeInsets.symmetric(vertical: 10),
                                colors: VideoProgressColors(
                                  backgroundColor: AppColors.white,
                                  playedColor: AppColors.darkBlue,
                                ),
                              ),
                              if (!widget.isVillage) VideoViewTitleViewsRow(video: widget.video!),
                              if (widget.isVillage) ...[
                                Container(
                                  padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      TappableText(
                                        text: widget.video?.title.isEmpty ?? false
                                            ? AppLanguage.noTitle
                                            : widget.video!.title,
                                        fontWeight: FontWeight.bold,
                                        fontColor: FontColor.white,
                                        overflow: TextOverflow.ellipsis,
                                        onTap: () => Navigation.openProfile(context,
                                            userId: widget.video!.author, startPageIndex: 3),
                                      ),
                                      TextDisplay(
                                        fontColor: FontColor.white,
                                        text: "${widget.video!.views} ${AppLanguage.views.toLowerCase()}",
                                      )
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
                                  child: ShowMoreTextDisplayByNumLines(
                                    fullText: widget.video!.description,
                                    startMaxLines: 2,
                                    fontSize: FontSize.normalPlus,
                                    fontColor: FontColor.white,
                                    retractable: true,
                                    moreTextFontColor: FontColor.appAccent,
                                    moreTextFontSize: FontSize.small
                                  ),
                                ),
                              ] else ...[
                                widget.iconRow!,
                              ],
                              Space()
                            ])),
                      if (widget.ellipseChild != null)
                        Align(alignment: Alignment.topRight, child: widget.ellipseChild),
                      
                    ],
                    
                  ));
  }

  void _pickVideo() async {
    if (widget.introVideo) {
      AppDialog.messageDialog(context,
          message: AppLanguage.introVideoLengthOrientWarning,
          buttonText: AppLanguage.gotIt,
          onOkClick: () => _selectVideo());
    } else {
      _selectVideo();
    }
  }

  void _selectVideo() async {
    final video = await AppMethods.importGalleryVideo(
        context: context, timeLimitInMin: widget.introVideo ? 1 : null);
    if (video != null) {
      _controller = VideoPlayerController.file(video)..initialize().then((_) => _doneLoading());
      if (widget.onChangeSource != null) {
        widget.onChangeSource!(video.path);
      }
    }
  }

  void _toggleIcons() => setState(() => _showingIcons = !_showingIcons);

  void _videoOnTap() {
    if (_loaded && !widget.isLocked) {
      if (widget.sourceUrl.isEmpty) {
        _pickVideo();
      } else if (widget.gridView && !widget.fullScreen) {
        widget.onDoubleTap != null ? widget.onDoubleTap!() : null;
      } else {
        _toggleIcons();
      }
    }
  }

  void _pauseVideo() {
    _controller?.pause();
    setState(() {
      _paused = true;
      _userPaused = true;
    });
  }

  void _playVideo() {
    _controller?.play();
    setState(() {
      _paused = false;
      _userPaused = false;
    });
    setState(() => _showingIcons = false);
    _onViewed();
  }

  void _doneLoading() {
    setState(() => _loaded = true);
    if (_controller!.value.duration < Duration(minutes: 3)) {
      _controller!.addListener(() {
        if (_controller!.value.position == _controller!.value.duration) {
          if (_numberOfPlays >= 3) {
            _controller!.seekTo(Duration(seconds: 0));
            setState(() {
              _paused = true;
              _showingIcons = true;
            });
          } else if (_numberOfPlays < 3) {
            _controller!.play();
            setState(() => _numberOfPlays++);
          }
        }
      });
    } else {
      _controller!.addListener(() {
        if (_controller!.value.position == _controller!.value.duration) {
          setState(() {
            _paused = true;
            _showingIcons = true;
          });
        }
      });
    }
  }

  void _onDoubleTap() {
    if (widget.fullScreen) {
      Navigator.pop(context);
    } else if (widget.onDoubleTap != null) {
      widget.onDoubleTap!();
    }
  }

  void _onVisibilityChanged(VisibilityInfo visibility) {
    if ((widget.isVillage || widget.introVideo)) {
      if (visibility.visibleFraction == 0 && _isVisible == true && mounted) {
        if (!_paused && _controller != null) {
          _controller!.pause();
        }
        setState(() {
          _paused = true;
          _isVisible = false;
        });
      }
      if (visibility.visibleFraction > 0 && !_userPaused && _isVisible == false) {
        if (_paused) {
          _controller!.play();
        }
        _onViewed();
        setState(() {
          _numberOfPlays = 0;
          _paused = false;
          _isVisible = true;
          _showingIcons = false;
        });
      }
    }
  }

  _onViewed() {
    if (!_viewedByUser && widget.video != null) {
      Database database = Database(userId: "");
      Video videoState = widget.video!;
      videoState.views++;
      database.updateUserProfileVideo(
        videoUserId: videoState.author,
        update: videoState.toMap(),
      );
      setState(() => _viewedByUser = true);
      _addVideoToUserRecentViews(database, videoState);
    }
  }

  _addVideoToUserRecentViews(Database database, Video videoState) async {
    // Add video to user's recently viewed
      late RecentReadView view;
      UserInfo info = widget.currentUserInfo;
      database.downloadUserRecentlyViewedVideos(viewUserId: info.userId).then((snapshot) {
        final documentList = (snapshot as QuerySnapshot).docs;
        List<RecentReadView> userViews = [];
        for (var element in documentList) {
          final elementData = (element.data() ?? {}) as Map<String, dynamic>;
          userViews.add(RecentReadView.fromMap(elementData));
        }
        int index = userViews.indexWhere((view) => view.id == videoState.id);
        if (index != -1) {
          userViews[index].datetime = TimeStamp.now();
          database.updateUserRecentlyViewedVideo(
              viewUserId: info.userId, view: userViews[index].toMap());
        } else {
          view = RecentReadView(datetime: TimeStamp.now(), id: videoState.id!);
          database.uploadUserRecentlyViewedVideo(viewUserId: info.userId, view: view.toMap());
        }
      });
  }
}
