import 'dart:async';
import 'package:http/http.dart' as http;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/recent_read_view.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/profile_video_dialog/profile_video_dialog_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/video_view/widgets/description_date.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/video_view/widgets/title_views_row.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/video_player/widgets/intro_video_camera_upload.dart';
import 'package:mura/widgets/video_player/widgets/lock_icon.dart';
import 'package:mura/widgets/video_player/widgets/mute_icon.dart';
import 'package:mura/widgets/video_player/widgets/play_pause_icon.dart';
import 'package:mura/widgets/video_player/widgets/reverse_forward_icon.dart';
import 'package:perfect_volume_control/perfect_volume_control.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:last_pod_player/last_pod_player.dart';

class YTVideoPlayer extends StatefulWidget {
  const YTVideoPlayer(
      {super.key,
      required this.sourceUrl,
      required this.height,
      required this.width,
      this.videoSource = MediaSourceType.web,
      this.onChangeSource,
      this.ellipseChild,
      this.isVillage = false,
      this.isEdit = false,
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
      this.isThumbnail = false,
      required this.currentUserInfo});

  final double height;
  final double width;
  final bool isEdit;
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
  final bool isThumbnail;

  @override
  State<YTVideoPlayer> createState() => _YTVideoPlayerState();
}

class _YTVideoPlayerState extends State<YTVideoPlayer> {
  PodPlayerController? _controller;
  final Key _visibilityKey = Key(DateTime.now().forID);
  bool _isErrorOccured = false;
  bool _paused = true;
  bool _muted = true;
  // bool _userPaused = false;
  bool _viewedByUser = false;
  bool _showingIcons = true;
  bool _hasThumbnail = true;
  // int _numberOfPlays = 0;
  // bool _videoStarted = false;
  Completer videoPlayerInitialized = Completer();

  // final List<String> _ids = [
  //   'Vn2v6ajA7U0',
  //   'nPt8bK2gbaU',
  //   'gQDByCdjUXw',
  //   'iLnmTe5Q2Qw',
  //   '_WoCV4c6XOE',
  //   'KmzdUe0RSJo',
  //   '6jZDSSZZxjQ',
  //   'p2lYr3vM_1w',
  //   '7QUtEmBT_-w',
  //   '34_PXCzGw1M',
  // ];

  @override
  void initState() {
    // String? videoId = widget.sourceUrl;
    // ...removed debug print...
    PodVideoPlayer.enableLogs = true;
    PodVideoPlayer.enableGetxLogs = true;

    checkThumbnail('https://img.youtube.com/vi/${convertUrlToId(widget.sourceUrl)}/0.jpg')
        .then((value) => _hasThumbnail = value);

    if (widget.sourceUrl.isEmpty) {
      _controller = null;
      _isErrorOccured = true;
    }

    if (widget.gridView) {
      _showingIcons = false;
    }
    super.initState();
  }

  @override
  void dispose() {
    if (_controller != null) {
      _controller!.removeListener(() {});
      debugPrint("disposing");
      _controller!.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.introVideo) {
      _controller?.play();
    }
    _controller?.hideOverlay();
    if (widget.rebuild) {
      widget.afterRebuild?.call();
    }
    return TappableContainer(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: Color.fromARGB(255, 28, 27, 27),
        ),
        onTap: () => _videoOnTap(),
        onDoubleTap: () => widget.isLocked ? null : _onDoubleTap(),
        child: widget.sourceUrl.isEmpty
            ? Icon(
                Icons.camera_alt_rounded,
                color: AppColors.white,
              )
            : VisibilityDetector(
                key: _visibilityKey,
                onVisibilityChanged: (VisibilityInfo visibility) =>
                    _onVisibilityChanged(visibility),
                child: FutureBuilder(
                    future: videoPlayerInitialized.future,
                    builder: (context, snapshot) {
                      return FutureBuilder(
                          future: checkId("https://youtu.be/${widget.sourceUrl.split("/").last}"),
                          builder: (context, snapshot) {
                            return Stack(
                              children: [
                                if (snapshot.hasData && _controller != null) ...[
                                  if (snapshot.data == false || _isErrorOccured) ...[
                                    errorScreen()
                                  ] else ...[
                                    if (widget.gridView && !widget.fullScreen && _hasThumbnail) ...[
                                      Image.network(
                                        'https://img.youtube.com/vi/${convertUrlToId(widget.sourceUrl)}/0.jpg', //https://youtu.be/Vn2v6ajA7U0
                                        height: widget.height,
                                        width: widget.width,
                                        fit: BoxFit.fill,
                                      ),
                                    ] else ...[
                                      ...customYTPlayerWidget()
                                    ]
                                  ],
                                ] else ...[
                                  Center(child: LoadingIndicator()),
                                ],
                                if (widget.ellipseChild != null)
                                  Align(alignment: Alignment.topRight, child: widget.ellipseChild),
                              ],
                            );
                          });
                    }),
              ));
  }

  Widget errorScreen() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: const [
          Space(),
          Icon(
            Icons.error_outline,
            color: Colors.grey,
          ),
          Space(),
          Flexible(
            child: Text(
              "An error occured. Possibly an incorrect url or invalid video source",
              style: TextStyle(color: Colors.white),
            ),
          ),
          Space()
        ],
      ),
    );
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
    SlidingPopUp.slidingPopUpBottom(
      context,
      height: SlidingPopUpHeight.small,
      title: AppLanguage.uploadVideo,
      child: ProfileVideoDialogContent(
        onDone: (Video video) => widget.onChangeSource!(video.sourceUrl),
        introVideo: widget.introVideo,
        userInfo: widget.currentUserInfo,
      ),
    );
  }

  List<Widget> customYTPlayerWidget() {
    return [
      !widget.fullScreen
          ? PodVideoPlayer(
              controller: _controller!,
              alwaysShowProgressBar: false,
              frameAspectRatio: widget.width / widget.height,
              matchVideoAspectRatioToFrame: true,
              overlayBuilder: (options) {
                return SizedBox();
              },
              podProgressBarConfig:
                  PodProgressBarConfig(height: 0, circleHandlerColor: Colors.transparent),
              onVideoError: () {
                return errorScreen();
              },
            )
          : Container(
              height: double.infinity,
              width: double.infinity,
              color: AppColors.black,
              child: PodVideoPlayer(
                controller: _controller!,
                alwaysShowProgressBar: false,
                overlayBuilder: (options) {
                  return SizedBox();
                },
                frameAspectRatio: widget.width / widget.height,
                matchVideoAspectRatioToFrame: true,
                podProgressBarConfig:
                    PodProgressBarConfig(height: 0, circleHandlerColor: Colors.transparent),
                onVideoError: () {
                  return errorScreen();
                },
              ),
            ),

      if (_showingIcons &&
          !widget.introVideo &&
          !widget.isLocked &&
          !_isErrorOccured &&
          !widget.isThumbnail) ...[
        if (!_paused)
          ReverseForwardIcon(
              isVillage: widget.isVillage,
              isForward: false,
              videoWidth: widget.width,
              onTap: () => _controller!.videoSeekBackward(Duration(seconds: 5))),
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
              onTap: () => _controller!.videoSeekForward(Duration(seconds: 5))),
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
            if (mounted) {
              if (_muted) {
                PerfectVolumeControl.getVolume().then((value) => _controller!.unMute());
                setState(() => _muted = false);
              } else {
                _controller!.mute();
                setState(() => _muted = true);
              }
            }
          },
        ),
      if (widget.introVideo && widget.showIntroUploadOption)
        IntroVideoCameraUpload(onTap: () => _pickVideo()), // TO-DO!
      if (widget.fullScreen && widget.video != null && !widget.isEdit && _showingIcons)
        Align(
            alignment: Alignment.bottomCenter,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              PodProgressBar(
                tag: _controller!.getTag,
                podProgressBarConfig: PodProgressBarConfig(
                  backgroundColor: AppColors.white,
                  playingBarColor: AppColors.darkBlue,
                ),
              ),
              VideoViewTitleViewsRow(video: widget.video!),
              if (widget.isVillage) ...[
                VideoViewDescriptionDate(video: widget.video!, bcast: true),
              ] else ...[
                widget.iconRow!,
              ],
              Space()
            ])),
    ];
  }

  void _toggleIcons() {
    if (mounted) {
      setState(() => _showingIcons = !_showingIcons);
    }
  }

  void _videoOnTap() {
    if (!widget.isLocked) {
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
    _controller!.pause();
    if (mounted) {
      setState(() {
        _paused = true;
        // _userPaused = true;
      });
    }
  }

  void _playVideo() {
    if (mounted) {
      setState(() {
        // _videoStarted = true;
        _paused = false;
        // _userPaused = false;
        _showingIcons = false;
      });
      _controller!.play();
      _onViewed();
    }
  }

  void _doneLoading() {
    if (_controller!.videoPlayerValue!.duration < Duration(minutes: 3)) {
    } else {
      _controller!.addListener(() {
        if (_controller!.videoPlayerValue!.position == _controller!.videoPlayerValue!.duration &&
            mounted) {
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
      _pauseVideo();
      widget.onDoubleTap!();
    }
  }

  void _onVisibilityChanged(VisibilityInfo visibility) {
    if (visibility.visibleFraction >= 0.55) {
      _controller ??= PodPlayerController(
          playVideoFrom: PlayVideoFrom.youtube(
            'https://youtu.be/${widget.sourceUrl.split("/").last}',
          ),
          podPlayerConfig: const PodPlayerConfig(
              wakelockEnabled: false,
              autoPlay: false,
              isLooping: true,
              videoQualityPriority: [1080, 720, 360]));

      if (!widget.gridView || widget.fullScreen) {
        _controller!.initialise().catchError((error) {
          _isErrorOccured = true;
        }).then((value) {
          if (!_isErrorOccured) {
            if (!videoPlayerInitialized.isCompleted) {
              videoPlayerInitialized.complete(true);
            }
            _doneLoading();
          }
        });

        if (!_isErrorOccured) {
          _controller?.addListener(() {
            if (_controller!.isInitialised) {
              _controller!.hideOverlay();

              if (!_controller!.isVideoPlaying) {
                _paused = true;
              }

              if (_controller!.isVideoPlaying) {
                _paused = false;
              }
            }
          });

          if (widget.introVideo) {
            debugPrint("Here");
            _playVideo();
          }
        }
      } else {
        videoPlayerInitialized.complete(true);
      }
    } else {
      _controller?.pause();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller?.dispose();
        if (mounted) {
          setState(() {
            _controller = null;
            videoPlayerInitialized = Completer(); // resets the Completer
          });
        }
      });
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
      if (mounted) {
        setState(() => _viewedByUser = true);
      }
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

  Future<bool> checkId(String? url) async {
    if (url == null) {
      return false;
    }
    final response =
        await http.get(Uri.parse('https://www.youtube.com/oembed?url=$url&format=json'));
    bool isIdValid = response.body != "Not found";

    if (!isIdValid && mounted) {
      setState(() {
        _isErrorOccured = true;
      });
    }
    return isIdValid;
  }

  Future<bool> checkThumbnail(String? url) async {
    if (url == null) {
      return false;
    }
    final response = await http
        .get(Uri.parse('https://img.youtube.com/vi/${convertUrlToId(widget.sourceUrl)}/0.jpg'));

    return response.statusCode != 404;
  }

  String? convertUrlToId(String url, {bool trimWhitespaces = true}) {
    if (!url.contains("http") && (url.length == 11)) return url;
    if (trimWhitespaces) url = url.trim();

    for (var exp in [
      RegExp(r"^https:\/\/(?:www\.|m\.)?youtube\.com\/watch\?v=([_\-a-zA-Z0-9]{11}).*$"),
      RegExp(
          r"^https:\/\/(?:www\.|m\.)?youtube(?:-nocookie)?\.com\/embed\/([_\-a-zA-Z0-9]{11}).*$"),
      RegExp(r"^https:\/\/youtu\.be\/([_\-a-zA-Z0-9]{11}).*$")
    ]) {
      Match? match = exp.firstMatch(url);
      if (match != null && match.groupCount >= 1) return match.group(1);
    }

    return null;
  }
}
