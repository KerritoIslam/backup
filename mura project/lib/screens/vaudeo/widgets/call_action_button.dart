import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';

enum CallAction {endCall, pickCall}

class CallActionButton extends StatelessWidget {
  const CallActionButton({
    super.key,
    required this.onTap,
    required this.callAction,
    this.isVideoCall = false,
    this.size = 80,
  });

  final Function() onTap;
  final double size;
  final CallAction callAction;
  final bool isVideoCall;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            width: size/13.3, 
            color: callAction == CallAction.endCall ? AppColors.endCallButtonBorder : AppColors.pickCallButtonBorder
          )
        ),
        child: Center(
          child: Icon(
            callAction == CallAction.endCall ? Icons.call_end : (isVideoCall ? Icons.videocam : Icons.call), 
            color: callAction == CallAction.endCall ? AppColors.endCallButton : AppColors.pickCallButton,
            size: size/2,
          )
        ),
      ),
    );
  }
}