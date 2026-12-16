import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';

class PlayPauseIcon extends StatelessWidget {
  const PlayPauseIcon({
    super.key,
    required this.paused,
    required this.isVillage,
    required this.onTap,
    required this.videoWidth
  });

  final bool paused;
  final bool isVillage;
  final VoidCallback onTap;
  final double videoWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TappableIcon(
        paused ? Icons.play_arrow_rounded : Icons.pause,
        size: videoWidth * .35,
        onTap: () => onTap(),
      color: AppColors.transparent,
      isDecorated: true,
      )
    );
  }
}