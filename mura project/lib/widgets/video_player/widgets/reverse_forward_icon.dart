import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';


class ReverseForwardIcon extends StatelessWidget {
  const ReverseForwardIcon({
    super.key,
    required this.isVillage,
    required this.onTap,
    required this.isForward,
    required this.videoWidth
  });

  final bool isVillage;
  final VoidCallback onTap;
  final bool isForward;
  final double videoWidth;

  @override
  Widget build(BuildContext context) {
    double padding = videoWidth * .05;
    return Padding(
      padding: EdgeInsets.only(
        left: isForward ? 0 : padding,
        right: isForward ? padding : 0
      ),
      child: Align(
        alignment: isForward ? Alignment.centerRight : Alignment.centerLeft,
            child: Transform.scale(
                scaleX: isForward ? -1 : 1,
                child: TappableIcon(
                  Icons.replay,
                  color: AppColors.transparent,
                  size: videoWidth * .20,
                  onTap: () => onTap(),
                  isDecorated: true,
                ))
      )
    );
  }
}