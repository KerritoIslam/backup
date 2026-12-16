import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/call_log.dart';
import 'package:mura/models/call_model.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'dart:math' as math;

class VaudeoListTile extends StatefulWidget {
  const VaudeoListTile({
    super.key,
    required this.callLog,
    required this.isCaller,
    required this.otherUserId,
  });

  final CallLog callLog;
  final bool isCaller;
  final String otherUserId;
  @override
  State<VaudeoListTile> createState() => VaudeoListTileState();
}

class VaudeoListTileState extends State<VaudeoListTile> {
  String get avatarUrl =>
      widget.isCaller ? widget.callLog.receiverPic : widget.callLog.callerPic;
  String get title => widget.isCaller
      ? widget.callLog.receiverName
      : widget.callLog.callerTitle;
  String get status {
    if (widget.callLog.status == CallStatus.declined && widget.isCaller) {
      return AppLanguage.declined;
    }
    if (widget.isCaller) {
      return AppLanguage.caller;
    }
    if (widget.callLog.isEmergency && !widget.isCaller) {
      return AppLanguage.emergency;
    }

    if (widget.callLog.status == CallStatus.missed &&
        !widget.isCaller &&
        !widget.callLog.isEmergency) {
      return AppLanguage.missed;
    }
    if (!widget.isCaller && !widget.callLog.isEmergency) {
      return AppLanguage.receiver;
    }
    return AppLanguage.receiver;
  }

  IconData get iconData {
    if (widget.callLog.callType == CallType.voiceCall) {
      if (widget.callLog.status == CallStatus.declined) {
        return Icons.phone_disabled_rounded;
      } else {
        return Icons.call;
      }
    } else {
      if (widget.callLog.status == CallStatus.declined) {
        return Icons.videocam_off;
      } else {
        return Icons.videocam_outlined;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
      child: ListTile(
        contentPadding:
            EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6,
                  child: TextDisplay(
                    overflow: TextOverflow.ellipsis,
                    text: title,
                    fontSize: FontSize.xlarge,
                  ),
                ),
                Row(
                  children: [
                    Transform(
                      alignment: Alignment.center,
                      transform: widget.callLog.status == CallStatus.declined &&
                              widget.callLog.callType == CallType.voiceCall
                          ? Matrix4.rotationY(math.pi)
                          : Matrix4.identity(),
                      child: Icon(iconData,
                          color: widget.callLog.isEmergency && !widget.isCaller
                              ? AppColors.red
                              : ((widget.callLog.status == CallStatus.missed &&
                                          !widget.isCaller) ||
                                      widget.callLog.status ==
                                          CallStatus.declined)
                                  ? AppColors.feintDark
                                  : AppColors.acceptGreen),
                    ),
                    Text(status),
                  ],
                ),
              ],
            ),
            TextDisplay(
              overflow: TextOverflow.ellipsis,
              text: widget.callLog.callCreateTime.chatFormatted,
              fontSize: FontSize.small,
              fontColor: FontColor.primary,
            ),
          ],
        ),
        //avatar
        leading: GestureDetector(
          onTap: () {
            Navigation.openProfile(context, userId: widget.otherUserId);
          },
          child: SizedBox(
            height: Dimensions.SMALL_AVATAR_HEIGHT,
            width: Dimensions.SMALL_AVATAR_HEIGHT,
            child: ClipRRect(
                borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
                child: avatarUrl.isEmpty
                    ? Image.asset(
                        Assets.home_profile,
                        fit: BoxFit.cover,
                      )
                    : Image.network(
                        avatarUrl,
                        fit: BoxFit.cover,
                      )),
          ),
        ),
      ),
    );
  }
}
