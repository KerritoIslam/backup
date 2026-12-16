import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/recent_read_view.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/dropdowns/widgets/dropdown_template.dart';
import 'package:mura/widgets/text_display.dart';

class ProfileVideoStudyFolderDropdown extends StatelessWidget {
  const ProfileVideoStudyFolderDropdown({
    super.key,
    required this.userInfo,
    this.videoStudy,
    this.onChanged,
    this.mainPageSort = false,
    this.onFilterFolderIdSelect,
    this.onFilterFolderNonIdSelect,
    this.sortedByFolderName,
    required this.profileVideoStudyType,
    this.recentlyViewedVideoStudys,
    this.dropDownIcon,
    this.newStudyVideo = false,
    this.color,
    this.iconColor,
    this.hintColor,
    this.textColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.selectedItemColor
  });

  final UserInfo? userInfo;
  final VideoStudy? videoStudy;
  final Function(VideoStudy)? onChanged;
  final bool mainPageSort;
  final Function(String)? onFilterFolderIdSelect;
  final Function(ProfileVideoStudyNonIdFolderFilter)? onFilterFolderNonIdSelect;
  final String? sortedByFolderName;
  final ProfileVideoStudyType profileVideoStudyType;
  final List<RecentReadView>? recentlyViewedVideoStudys;
  final Widget? dropDownIcon;
  final bool newStudyVideo;
                      
  final Color? color;
  final Color? iconColor;
  final FontColor? hintColor;
  final FontColor? textColor;
  final Color? borderColor;
  final double? borderWidth;
  final double? borderRadius;
  final FontColor? selectedItemColor;


  @override
  Widget build(BuildContext context) {
    bool isVideo = profileVideoStudyType == ProfileVideoStudyType.video;
    return ProfileVideoStudyUploadDropdownTemplate(
      newStudyVideo: newStudyVideo,
      dropDownIcon: dropDownIcon,
      hint: AppLanguage.selectFolder,
      listItems: (isVideo ? userInfo?.videoFolders : userInfo?.studyFolders) ?? [],
      isPrograms: false,
      videoStudy: videoStudy,
      selectedFolderIds: _selectedFolders(isVideo),
      userInfo: userInfo,
      onFoldersChanged: onChanged,
      mainPageSort: mainPageSort,
      onFilterFolderIdSelect: onFilterFolderIdSelect,
      onFilterFolderNonIdSelect: onFilterFolderNonIdSelect,
      sortedByFolderName: sortedByFolderName,
      profileVideoStudyType: profileVideoStudyType,
      recentlyViewedVideoStudys: recentlyViewedVideoStudys,
      color: color,
      borderColor: borderColor,
      borderWidth: borderWidth,
      textColor: textColor,
      hintColor: hintColor,
      borderRadius: borderRadius,
      selectedItemColor: selectedItemColor,
      iconColor: iconColor,
    );
  }

  List<String> _selectedFolders(bool isVideo) =>
      ((isVideo ? userInfo?.videoFolders! : userInfo?.studyFolders!) ?? [])
          .where((folder) => videoStudy?.folderIds!.contains(folder.id) ?? false)
          .toList()
          .map((folder) => folder.id!)
          .toList();
}
