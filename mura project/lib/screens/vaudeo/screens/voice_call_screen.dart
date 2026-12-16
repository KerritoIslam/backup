import 'dart:async';

import 'package:flutter/material.dart';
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
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mura/configs/agora_configs.dart' as agora_configs;
import 'package:mura/utils/vaudeo_call_utils/call_utilities.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';

class VoiceCallScreen extends StatefulWidget {
  VoiceCallScreen({required this.call, super.key});
  final CallMethods callMethods = CallMethods();
  final Call call;

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> {
  late UserModel user;
  late StreamSubscription callStreamSubscription;
  int uid = 0;

  // UI Control Variables

  bool audioMuted = false;
  bool onLoudspeaker = false;
  bool _autoEnd = false;
  late int _callTimer;
  late int _ringDuration;
  late Timer _ringTimer;

  // AGORA VARIABLES

  String? token;
  int? _remoteUid;
  bool _isJoined = false;
  bool _isDeclined = false;
  late RtcEngine agoraEngine;
  bool agoraIsInitialized = false;

  showMessage(String message) {
      AppMethods.showToast(context, message: message);
  }

  @override
  void initState() {
    super.initState();
    _callTimer = agora_configs.callTimeLimit;
    _ringDuration = agora_configs.ringTimeLimit;
    if(widget.call.hasDialed){
      FlutterRingtonePlayer().play(fromAsset: Assets.callerRingTone,looping: true);
    }
    addPostFrameCallback();
    setupVoiceSDKEngine();
    startRingTimer();
  }
  

  @override
  Widget build(BuildContext context) {
      return Scaffold(
      backgroundColor: AppColors.transparent,
      body: GlassContainer(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _title,
              _subtitle,
              _timer,
              _space,
              _avatar,
              Space( spacing: Spacing.large,),
              _space,
              _toolbar
            ],
          )
        ),
      ),
    );
  }

  Widget get _toolbar{
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: ToolbarButton(
            icon: audioMuted ? Icons.mic_off : Icons.mic,
            toggleWith: audioMuted,
            onPressed: _onToggleMute, 
            isDisabled: !_isJoined,
            largeButton: true,
          ),
        ),
        Expanded(
          child: CallActionButton(
            callAction: CallAction.endCall,
            onTap: () async {
              await widget.callMethods.closeCall(call: widget.call);
            },
          ),
        ),
        Expanded(
          child: ToolbarButton(
            icon: onLoudspeaker ? Icons.volume_off_rounded : Icons.volume_up,
            toggleWith: onLoudspeaker,
            onPressed: _onToggleLoudspeaker, 
            isDisabled: !_isJoined,
            largeButton: true,
          ),
        ),
      ],
    );
  }

  Widget get _avatar{
    return VaudeoCallAvatar(
      networkImage: widget.call.hasDialed ? widget.call.receiverPic : widget.call.callerPic, 
      widgetSize: VaudeoCallAvatarSize.large,
    );
  }

  Widget get _space {
    return Column(
      children: const [
        Space( spacing: Spacing.xxxlarge,),
        Space( spacing: Spacing.xxxlarge,),
      ],
    );
  }

  Widget get _timer{
    return TextDisplay(
      text: _statusText,
      fontSize: FontSize.normal, 
      fontColor: FontColor.deepBlue,
    );
  }

  Widget get _subtitle{
    return Container(
      padding: EdgeInsets.symmetric(horizontal: widget.call.isEmergency ? 5 : 0),
      decoration: BoxDecoration(
        border: widget.call.isEmergency ? Border.all(color: AppColors.white, width: 2) : null,
        color: widget.call.isEmergency ? AppColors.red : AppColors.transparent,
        borderRadius: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING))
      ),
      child: TextDisplay(
        text: _getCallSubtitle, 
        fontSize: FontSize.xlarge, 
        fontColor: widget.call.isEmergency ? FontColor.white : FontColor.deepBlue,
      ),
    );
  }

  Widget get _title {
    return TextDisplay(
      textAlign: TextAlign.center,
      text: _getCallTitle, 
      fontSize: FontSize.huge, 
      fontWeight: FontWeight.bold, 
      fontColor: FontColor.deepBlue,
    );
  }

  String get _getCallTitle{
    return widget.call.hasDialed ? widget.call.receiverName : '${widget.call.callerTitle} ${widget.call.callerName}';
  }

  String get _getCallSubtitle{
    if (widget.call.isEmergency) {
      if (widget.call.hasDialed){
      return "${widget.call.firstNameEC}'s ${AppLanguage.emergencyContact}";
      }else{
      return '${AppLanguage.emergency} for ${widget.call.firstNameEC} ';
      }
    } else if (widget.call.hasDialed) {
      return '${AppLanguage.In} ${widget.call.programTitle}';
    } else {
      return '${AppLanguage.from} ${widget.call.programTitle}';
    }
  }

  addPostFrameCallback(){
    WidgetsBinding.instance.addPostFrameCallback((_) {
      user = UserModel.of(context);
      callStreamSubscription = widget.callMethods.callStream(uid: user.userId).listen((DocumentSnapshot snapshot) {
        if(snapshot.data() == null) {
          setState(() {
            _isDeclined = true;
          });
          FlutterRingtonePlayer().stop();
          if(_remoteUid == null && !_autoEnd) showMessage(AppLanguage.callDeclined);
          Future.delayed(AppConstants.reverseAction).then((value) => Navigator.pop(context));
        }
      });
     }
    );
  }

  void _onToggleMute() {
    setState(() {
      audioMuted = !audioMuted;
    });
    agoraEngine.muteLocalAudioStream(audioMuted);
  }

  void _onToggleLoudspeaker() {
    setState(() {
      onLoudspeaker = !onLoudspeaker;
    });
    agoraEngine.setEnableSpeakerphone(onLoudspeaker);
  }

  Future<void> setupVoiceSDKEngine() async {
    await [Permission.microphone].request();

    try{
      token = await CallUtilities.getToken(channelId: widget.call.channelId, userId: '0');
    } catch (e){
      FlutterRingtonePlayer().stop();
      showMessage(AppLanguage.errorOccurredPleaseRetry);
      widget.callMethods.endCall(call: widget.call);
    }
    if(token == null){
      FlutterRingtonePlayer().stop();
      showMessage(AppLanguage.errorOccurredPleaseRetry);
      widget.callMethods.endCall(call: widget.call);
    }

    if(mounted){
      agoraEngine = createAgoraRtcEngine();
      await agoraEngine.initialize(const RtcEngineContext(
          appId: agora_configs.appId,
      ));

      agoraIsInitialized = true;

      agoraEngine.registerEventHandler(
      RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          setState(() {
              _isJoined = true;
          });
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          FlutterRingtonePlayer().stop();
          setState(() {
              _remoteUid = remoteUid;
              _ringTimer.cancel();
              startCallTimer();
          });
          },
          onUserOffline: (RtcConnection connection, int remoteUid,
              UserOfflineReasonType reason) {
            FlutterRingtonePlayer().stop();
            widget.callMethods.endCall(call: widget.call);
          },
      ),
      );
      join();
    }
  }

  void  join() async {
    ChannelMediaOptions options = const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        channelProfile: ChannelProfileType.channelProfileCommunication1v1,
    );
    agoraEngine.setDefaultAudioRouteToSpeakerphone(false);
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
    callStreamSubscription.cancel();
    super.dispose();
    if(agoraIsInitialized){
      Future.delayed(Duration.zero, () async {
        await agoraEngine.leaveChannel();
        await agoraEngine.release();
      });
    }
  }

  String get _statusText{
      String statusText;
      if(_isDeclined) {
        statusText = AppLanguage.callDeclined;
      } else if (!_isJoined) {
       statusText = AppLanguage.connecting;
      } else if (_remoteUid == null) {
        statusText = AppLanguage.connecting;
      } else {
        statusText = _timerString;
      }
      return statusText;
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
          if(widget.call.hasDialed) showMessage(AppLanguage.callEndedAfter15Mins);
          widget.callMethods.endCall(call: widget.call);
        } else {
          setState(() {
            _callTimer--;
          });
        }
      },
    );
  }

  String get _timerString {
    String minutes = (_callTimer ~/ 60).toString();
    String seconds = (_callTimer % 60).toString();

    if (seconds.length == 1) seconds = '0$seconds';
    if (minutes.length == 1) minutes = '0$minutes';

    return '$minutes : $seconds';
  }

  void startRingTimer() {
    Duration ringTime = Duration(seconds: _ringDuration);
    _ringTimer = Timer.periodic(
      ringTime,
      (Timer timer) {
        timer.cancel();
        if(_remoteUid == null) {
          setState(() {
            _autoEnd = true;
          });
          widget.callMethods.missedCall(call: widget.call);
        }
      },
    );
  }
}