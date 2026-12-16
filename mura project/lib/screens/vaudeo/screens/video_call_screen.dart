import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:mura/controllers/vaudeo_call_methods.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/call_model.dart';
import 'package:mura/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:mura/screens/vaudeo/widgets/call_action_button.dart';
import 'package:mura/screens/vaudeo/widgets/toolbar_button.dart';
import 'package:mura/screens/vaudeo/widgets/vaudeo_call_avatar.dart';
import 'package:mura/screens/vaudeo/widgets/video_call_timer_overlay.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mura/configs/agora_configs.dart' as agora_configs;
import 'package:mura/utils/vaudeo_call_utils/call_utilities.dart';

class VideoCallScreen extends StatefulWidget {
  VideoCallScreen({required this.call, super.key});
  final CallMethods callMethods = CallMethods();
  final Call call;

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  late UserModel user;
  late StreamSubscription callStreamSubscription;
  int uid = 0;

  // UI control variables

  bool audioMuted = false;
  bool videoMuted = false;
  bool remoteVideoMuted = true;
  bool _showToolbar = true;
  bool _autoEnd = false;
  late int _callTimer;
  late int _ringDuration;
  late Timer _ringTimer;
  late Timer _toolbarTimer;

  // AGORA Variables

  String? token;
  int? _remoteUid;
  bool _isJoined = false;
  bool _isDeclined = false;
  late RtcEngine agoraEngine;
  bool agoraIsInitialized = false;

  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  showMessage(String message) {
    AppMethods.showToast(context, message: message);
  }

  @override
  void initState() {
    super.initState();
    videoMuted = !widget.call.hasDialed; // Video is muted for receiver by default
    _callTimer = agora_configs.callTimeLimit;
    _ringDuration = agora_configs.ringTimeLimit;
    if(widget.call.hasDialed){
      FlutterRingtonePlayer().play(fromAsset: Assets.callerRingTone,looping: true);
    }
    addPostFrameCallback(); // Subscribe to Firebase vaudeo collection stream
    setupVideoSDKEngine(); // Init Agora
    startRingTimer();
    startToolbarTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Center(
        child: Stack(
          children: <Widget>[
            _viewColumn(),
            if (_showToolbar) _toolbar(),
          ],
        ),
      ),
    );
  }

  addPostFrameCallback() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      user = UserModel.of(context);
      callStreamSubscription =
          widget.callMethods.callStream(uid: user.userId).listen((DocumentSnapshot snapshot) {
        if (snapshot.data() == null) {
          setState(() {
            _isDeclined = true;
          });
          FlutterRingtonePlayer().stop();
          if (_remoteUid == null && !_autoEnd) showMessage(AppLanguage.callDeclined);
          Future.delayed(AppConstants.reverseAction).then((value) => Navigator.pop(context));
        }
      });
    });
  }

  Future<void> setupVideoSDKEngine() async {
    await [Permission.microphone, Permission.camera].request();

    try {
      token = await CallUtilities.getToken(channelId: widget.call.channelId, userId: '0');
    } catch (e) {
      FlutterRingtonePlayer().stop();
      showMessage(AppLanguage.errorOccurredPleaseRetry);
      widget.callMethods.endCall(call: widget.call);
    }
    if (token == null) {
      FlutterRingtonePlayer().stop();
      showMessage(AppLanguage.errorOccurredPleaseRetry);
      widget.callMethods.endCall(call: widget.call);
    }
    if (mounted) {
      agoraEngine = createAgoraRtcEngine();
      await agoraEngine.initialize(const RtcEngineContext(appId: agora_configs.appId));
      VideoEncoderConfiguration videoConfig = VideoEncoderConfiguration(
        dimensions:
            VideoDimensions(width: agora_configs.videoWidth, height: agora_configs.videoHeight),
        frameRate: agora_configs.frameRate,
        bitrate: agora_configs.bitrate,
      );

      agoraIsInitialized = true;

      agoraEngine.setVideoEncoderConfiguration(videoConfig);

      await agoraEngine.enableVideo();

      agoraEngine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {      
            FlutterRingtonePlayer().stop();
            // Local User Joins the Channel
            setState(() {
              _isJoined = true;
            });
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            FlutterRingtonePlayer().stop();
            // Remote user joins the channel
            setState(() {
              _remoteUid = remoteUid;
              remoteVideoMuted = false;
              _ringTimer.cancel();
              startCallTimer(); // Call Timer, completion of which triggers call auto end
            });
          },
          onRemoteVideoStateChanged: (connection, remoteUid, state, reason, elapsed) {
            // Show Avatar When Remote video is stopped/muted/frozen
            if (state == RemoteVideoState.remoteVideoStateStopped ||
                state == RemoteVideoState.remoteVideoStateFrozen ||
                state == RemoteVideoState.remoteVideoStateFailed) {
              setState(() {
                remoteVideoMuted = true;
              });
            } else {
              setState(() {
                remoteVideoMuted = false;
              });
            }
          },
          onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
            // End call if Remote user loses connection
            setState(() {
              _remoteUid = null;
            });
            FlutterRingtonePlayer().stop();
            widget.callMethods.endCall(call: widget.call);
          },
        ),
      );
      agoraEngine.muteLocalVideoStream(videoMuted);
      joinChannel();
    }
  }

  void joinChannel() async {
    await agoraEngine.startPreview();

    ChannelMediaOptions options = const ChannelMediaOptions(
      clientRoleType: ClientRoleType.clientRoleBroadcaster,
      channelProfile: ChannelProfileType.channelProfileCommunication,
    );

    await agoraEngine.joinChannel(
      token: token!,
      channelId: widget.call.channelId,
      options: options,
      uid: uid,
    );
  }

  @override
  void dispose() async {
    FlutterRingtonePlayer().stop();
    widget.callMethods.endCall(call: widget.call);
    if (agoraIsInitialized) {
      Future.delayed(Duration.zero, () async {
        await agoraEngine.leaveChannel();
        await agoraEngine.release();
      });
    }
    callStreamSubscription.cancel();
    _toolbarTimer.cancel();
    super.dispose();
  }

  Widget _viewColumn() {
    return GestureDetector(
      onTap: _toggleToolbar,
      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Expanded(child: _remoteVideo()),
              Expanded(child: _localPreview()),
            ],
          ),
          Positioned.fill(child: TimerOverlay(timerString: _timerString))
        ],
      ),
    );
  }

  void _onToggleMute() {
    setState(() {
      audioMuted = !audioMuted;
    });
    agoraEngine.muteLocalAudioStream(audioMuted);
  }

  void _onSwitchCamera() {
    agoraEngine.switchCamera();
  }

  void _onToggleVideo() {
    setState(() {
      videoMuted = !videoMuted;
    });
    agoraEngine.muteLocalVideoStream(videoMuted);
  }

  Widget _toolbar() {
    return Container(
      alignment: Alignment.bottomCenter,
      padding: EdgeInsets.symmetric(vertical: Dimensions.XXXLARGE_SPACE),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          ToolbarButton(
            icon: audioMuted ? Icons.mic_off : Icons.mic,
            toggleWith: audioMuted,
            onPressed: _onToggleMute,
            isDisabled: !_isJoined,
          ),
          ToolbarButton(
            onPressed: _onToggleVideo,
            icon: videoMuted ? Icons.videocam_off_rounded : Icons.videocam,
            toggleWith: videoMuted,
            isDisabled: !_isJoined,
          ),
          ToolbarButton(
            onPressed: _onSwitchCamera,
            icon: Icons.switch_camera,
            toggleWith: false,
            isDisabled: !_isJoined,
          ),
          Padding(
            padding: EdgeInsets.all(Dimensions.LARGE_MARGIN),
            child: CallActionButton(
              callAction: CallAction.endCall,
              onTap: () async{
                await widget.callMethods.closeCall(call: widget.call);
              },
              size: 60,
            ),
          ),
        ],
      ),
    );
  }

  void _toggleToolbar() {
    setState(() {
      _showToolbar = !_showToolbar;
    });
    _toolbarTimer.cancel();
    startToolbarTimer();
  }

  String get _timerString {
    String minutes = (_callTimer ~/ 60).toString();
    String seconds = (_callTimer % 60).toString();

    if (seconds.length == 1) seconds = '0$seconds';
    if (minutes.length == 1) minutes = '0$minutes';

    return '$minutes : $seconds';
  }

  Widget _localPreview() {
    return Container(
        alignment: Alignment.center,
        child: _isJoined
            ? videoMuted
                ? _noVideoAvatar(
                    image: widget.call.hasDialed ? widget.call.callerPic : widget.call.receiverPic,
                    title:
                        widget.call.hasDialed ? widget.call.callerName : widget.call.receiverName,
                  )
                : AgoraVideoView(
                    controller: VideoViewController(
                      rtcEngine: agoraEngine,
                      canvas: VideoCanvas(uid: 0),
                    ),
                  )
            : TextDisplay(
                text: AppLanguage.joiningChannel,
                fontColor: FontColor.white,
                textAlign: TextAlign.center,
              ));
  }

  Widget _noVideoAvatar({required String image, required title}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          VaudeoCallAvatar(
            networkImage: image,
            widgetSize: VaudeoCallAvatarSize.small,
          ),
          Space(
            spacing: Spacing.normal,
          ),
          TextDisplay(
            text: title,
            fontSize: FontSize.xlargeplus,
            fontColor: FontColor.white,
          ),
        ],
      ),
    );
  }

  Widget _remoteVideo() {
    if (_remoteUid != null) {
      return remoteVideoMuted
          ? _noVideoAvatar(
              image: widget.call.hasDialed ? widget.call.receiverPic : widget.call.callerPic,
              title: widget.call.hasDialed ? widget.call.receiverName : widget.call.callerName,
            )
          : AgoraVideoView(
              controller: VideoViewController.remote(
                rtcEngine: agoraEngine,
                canvas: VideoCanvas(uid: _remoteUid),
                connection: RtcConnection(channelId: widget.call.channelId),
              ),
            );
    } else {
      String msg;
        if (!widget.call.hasDialed) {
          if (widget.call.isEmergency) {
             msg = "${widget.call.callerTitle} is joining";
          } else {
            msg = AppLanguage.yourSpecialistIsJoining;
          }
        } else {
          if(_isDeclined){
            msg = AppLanguage.callDeclined;
          }
          else if (widget.call.isEmergency) {
            msg = "Awaiting ${widget.call.receiverName}  pickup";
          } else {
            msg = AppLanguage.awaitingClientPickup;
          }
        }
      return Center(
          child: TextDisplay(
        text: msg,
        fontColor: FontColor.white,
      ));
    }
  }

  void startCallTimer() {
    const oneSec = Duration(seconds: 1);
    Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_callTimer == 0) {
          setState(() {
            timer.cancel();
          });
          if (widget.call.hasDialed) showMessage(AppLanguage.callEndedAfter15Mins);
          widget.callMethods.endCall(call: widget.call);
        } else {
          setState(() {
            _callTimer--;
          });
        }
      },
    );
  }

  void startToolbarTimer() {
    const threeSec = Duration(seconds: 3);
    _toolbarTimer = Timer.periodic(
      threeSec,
      (Timer timer) {
        setState(() {
          timer.cancel();
          _showToolbar = false;
        });
      },
    );
  }

  void startRingTimer() {
    Duration ringTime = Duration(seconds: _ringDuration);
    _ringTimer = Timer.periodic(
      ringTime,
      (Timer timer) {
        timer.cancel();
        if (_remoteUid == null) {
          setState(() {
            _autoEnd = true;
          });
          widget.callMethods.missedCall(call: widget.call);
        }
      },
    );
  }
}
