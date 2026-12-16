import 'package:flutter/material.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/top_section/layout_folder_section/widgets/layout_icon.dart';

class ProfileVideoStudysLayoutIconButtons extends StatefulWidget {
  const ProfileVideoStudysLayoutIconButtons({
    super.key,
    required this.selectedLayout,
    required this.onTapLayoutIcon,
  });

  final ProfileVideoStudysLayout selectedLayout;
  final Function(ProfileVideoStudysLayout) onTapLayoutIcon;

  @override
  State<ProfileVideoStudysLayoutIconButtons> createState() =>
      _ProfileVideoStudysLayoutIconButtonsState();
}

class _ProfileVideoStudysLayoutIconButtonsState
    extends State<ProfileVideoStudysLayoutIconButtons> {
  late ProfileVideoStudysLayout _currentLayout;

  @override
  Widget build(BuildContext context) { 
    _currentLayout = widget.selectedLayout;
    return GestureDetector(
      onTap: _toggleLayout,
      child: _icon(_currentLayout),
    );
  }

  void _toggleLayout() {
    final newLayout = _currentLayout == ProfileVideoStudysLayout.list
        ? ProfileVideoStudysLayout.grid
        : ProfileVideoStudysLayout.list;

    setState(() {
      _currentLayout = newLayout;
    });

    widget.onTapLayoutIcon(newLayout);
  }

  Widget _icon(ProfileVideoStudysLayout layout) {
    return ProfileVideoStudysLayoutIcon(
      layout: layout,
      selectedLayout: _currentLayout,
      onTap: _toggleLayout,
    );
  }
}
