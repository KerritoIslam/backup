import 'package:flutter/material.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:mura/controllers/vaudeo_call_methods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/call_model.dart';
import 'package:mura/screens/vaudeo/widgets/call_action_button.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/screens/vaudeo/widgets/vaudeo_call_avatar.dart';

class VaudeoPickupScreen extends StatefulWidget {
  const VaudeoPickupScreen(
      {required this.call, this.isNotification = false, super.key});

  final Call call;
  final bool isNotification;

  @override
  State<VaudeoPickupScreen> createState() => _VaudeoPickupScreenState();
}

class _VaudeoPickupScreenState extends State<VaudeoPickupScreen> {
  final CallMethods callMethods = CallMethods();
  bool isPickUp = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isNotification) {
        callMethods.checkCallStatus(call: widget.call).then((accepted) {
          if (accepted) {
            setState(() {
              isPickUp = true;
            });
            if (widget.call.callType == CallType.videoCall) {
              Navigation.goToVideoCallScreen(context, call: widget.call);
            } else {
              Navigation.goToAudioCallScreen(context, call: widget.call);
            }
          } else {
            FlutterRingtonePlayer().play(
                fromAsset: Assets.receiverRingTone, looping: true);
          }
        });
      } else {
        FlutterRingtonePlayer().play(
            fromAsset: Assets.receiverRingTone, looping: true);
      }
    });
  }

  @override
  void dispose() {
    FlutterRingtonePlayer().stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: GlassContainer(
        child: Center(
            child: !isPickUp
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _title,
                      _subtitle,
                      _callType,
                      _space(true),
                      _avatar,
                      Space(
                        spacing: Spacing.large,
                      ),
                      _space(true),
                      _toolbar(context)
                    ],
                  )
                : SizedBox.shrink()),
      ),
    );
  }

  Widget get _title {
    return TextDisplay(
      text: '${widget.call.callerTitle} ${widget.call.callerName}',
      fontSize: FontSize.huge,
      fontWeight: FontWeight.bold,
      fontColor: FontColor.deepBlue,
    );
  }

  Widget get _subtitle {
    return Container(
      padding:
          EdgeInsets.symmetric(horizontal: widget.call.isEmergency ? 5 : 0),
      decoration: BoxDecoration(
          border: widget.call.isEmergency
              ? Border.all(color: AppColors.white, width: 2)
              : null,
          color:
              widget.call.isEmergency ? AppColors.red : AppColors.transparent,
          borderRadius: BorderRadius.all(
              Radius.circular(Dimensions.SMALL_CARD_ROUNDING))),
      child: TextDisplay(
        text: _getCallSubtitle,
        fontSize: FontSize.xlarge,
        fontColor:
            widget.call.isEmergency ? FontColor.white : FontColor.deepBlue,
      ),
    );
  }

  Widget get _callType {
    return TextDisplay(
      text: _callTypeString,
      fontSize: FontSize.normal,
      fontColor: FontColor.deepBlue,
    );
  }

  Widget get _avatar {
    return VaudeoCallAvatar(
      networkImage: widget.call.callerPic,
      widgetSize: VaudeoCallAvatarSize.large,
    );
  }

  Widget _space(bool isLarge) {
    return Column(
      children: const [
        Space(
          spacing: Spacing.xxxlarge,
        ),
        Space(
          spacing: Spacing.xxxlarge,
        ),
      ],
    );
  }

  Widget _toolbar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: CallActionButton(
            callAction: CallAction.endCall,
            onTap: () async {
              await callMethods.declineCall(call: widget.call);
              FlutterRingtonePlayer().stop();
            },
          ),
        ),
        Expanded(
          child: CallActionButton(
              callAction: CallAction.pickCall,
              isVideoCall: widget.call.callType == CallType.videoCall,
              onTap: () async {
                FlutterRingtonePlayer().stop();
                await callMethods.acceptCall(call: widget.call).then((_) {
                  if (widget.call.callType == CallType.videoCall) {
                    Navigation.goToVideoCallScreen(context, call: widget.call);
                  } else {
                    Navigation.goToAudioCallScreen(context, call: widget.call);
                    setState(() {
                      isPickUp = true;
                    });
                  }
                });
              }),
        ),
      ],
    );
  }

  String get _callTypeString {
    return '${AppLanguage.incoming} ${widget.call.callType == CallType.voiceCall
            ? AppLanguage.audio
            : AppLanguage.videoLowerCase} ${AppLanguage.call}';
  }

  String get _getCallSubtitle {
    if (widget.call.isEmergency) {
      return '${AppLanguage.emergency} for ${widget.call.firstNameEC} ';
    } else {
      return '${AppLanguage.from} ${widget.call.programTitle}';
    }
  }
}
