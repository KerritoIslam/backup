import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';

class ProfileVideoStudysLayoutIcon extends StatelessWidget {
  const ProfileVideoStudysLayoutIcon({
    super.key,
    required this.layout,
    required this.selectedLayout,
    required this.onTap,
  });

  final ProfileVideoStudysLayout layout;
  final ProfileVideoStudysLayout selectedLayout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(
        _getIconData(layout),
        size: layout == ProfileVideoStudysLayout.list ? null : Dimensions.MEDIUM_ICON_SIZE,
      ),
    );
  }

  IconData _getIconData(ProfileVideoStudysLayout layout) {
    switch (layout) {
      case ProfileVideoStudysLayout.grid:
        return Icons.list;
      case ProfileVideoStudysLayout.list:
        return Icons.grid_view_rounded;
    }
  }
}
