import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class ProfileVideoStudysSortTag extends StatelessWidget {
  const ProfileVideoStudysSortTag(
      {super.key,
      required this.sortMode,
      required this.selectedSortMode,
      required this.onTap,
      required this.isVideo});

  final ProfileVideoStudysSort sortMode;
  final ProfileVideoStudysSort selectedSortMode;
  final Function(ProfileVideoStudysSort) onTap;
  final bool isVideo;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Dimensions.TABBAR_HEIGHT,
      constraints: BoxConstraints(maxHeight: Dimensions.TABBAR_HEIGHT),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: sortMode == selectedSortMode ? Colors.white : Colors.transparent,
            width: 2,
          ),
        ),
      ),
      child: TappableText(
        text: _text,
        fontWeight: FontWeight.bold,
        fontColor: sortMode == selectedSortMode ? FontColor.white : FontColor.primary,
        fontSize: FontSize.normal,
        onTap: () => onTap(sortMode),
      ),
    );
  }

  String get _text {
    switch (sortMode) {
      case ProfileVideoStudysSort.recent:
        return AppLanguage.recent;
      case ProfileVideoStudysSort.helpful:
        return AppLanguage.helpful;
      case ProfileVideoStudysSort.viewed:
        return isVideo ? AppLanguage.viewed : AppLanguage.readers;
      case ProfileVideoStudysSort.comments:
        return AppLanguage.comments;
      case ProfileVideoStudysSort.questions:
        return AppLanguage.questions;
    }
  }
}