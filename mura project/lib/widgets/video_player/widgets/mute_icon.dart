import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';

class MuteIcon extends StatelessWidget {
  const MuteIcon({
    super.key,
    required this.muted, 
    required this.onTap
  });

  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TappableIcon(
        muted ? Icons.volume_mute : Icons.volume_up_rounded,
        size: MediaQuery.of(context).size.width * .2,
        onTap: () => onTap(),
      color: AppColors.transparent,
      isDecorated: true,
      )
    );
  }
}