import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/recent_read_view.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/dropdowns/widgets/dropdown_dialog_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/input_fields/dialog_dropdown.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class ProfileVideoStudyUploadDropdownTemplate extends StatelessWidget {
  const ProfileVideoStudyUploadDropdownTemplate(
      {super.key,
      required this.hint,
      required this.listItems,
      required this.isPrograms,
      this.onFoldersChanged,
      this.onProgramsChanged,
      this.videoStudy,
      this.selectedProgramIds,
      this.selectedFolderIds,
      required this.userInfo,
      this.mainPageSort = false,
      this.onFilterFolderIdSelect,
      this.onFilterFolderNonIdSelect,
      this.sortedByFolderName,
      required this.profileVideoStudyType,
      this.recentlyViewedVideoStudys,
      this.dropDownIcon,
      this.newStudyVideo,
      this.color,
      this.iconColor,
      this.hintColor,
      this.textColor,
      this.borderColor,
      this.borderWidth,
      this.borderRadius,
      this.selectedItemColor})
     ;

  final String hint;
  final List<dynamic> listItems;
  final bool isPrograms;
  final Function(VideoStudy)? onFoldersChanged;
  final Function(bool, bool, List<String>)? onProgramsChanged;
  final VideoStudy? videoStudy;
  final List<String>? selectedProgramIds;
  final List<String>? selectedFolderIds;
  final UserInfo? userInfo;
  final bool mainPageSort;
  final Function(String)? onFilterFolderIdSelect;
  final Function(ProfileVideoStudyNonIdFolderFilter)? onFilterFolderNonIdSelect;
  final String? sortedByFolderName;
  final ProfileVideoStudyType profileVideoStudyType;
  final List<RecentReadView>? recentlyViewedVideoStudys;
  final Widget? dropDownIcon;
  final bool? newStudyVideo;
                    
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
    return TappableContainer(
      child: newStudyVideo == true
          ? DialogDropdown(
              values: const [],
              hint: hint,
              leadingIconColor: FontColor.deepBlue,
              iconDisabledColor: AppColors.deepBlue,
            )
          : CustomDropDown(
              dropDownIcon: dropDownIcon,
              options: selectedFolderIds,
              disableSelect: true,
              color: color ?? AppColors.mainAccent,
              borderColor: borderColor ?? AppColors.feintDark,
              borderWidth: borderWidth ?? 1.0,
              textColor: textColor ?? FontColor.primary,
              hintColor: hintColor ?? FontColor.white,
              borderRadius: borderRadius,
              selectedItemColor: selectedItemColor ?? FontColor.primary,
              iconColor: iconColor ?? AppColors.buttonText,
              overrideValue: sortedByFolderName ?? hint,
            ),
      onTap: () {
        AppDialog.optionsDialog(
          context,
          content: ProfileVideoStudyDropdownDialogContent(
            listItems: listItems,
            isPrograms: isPrograms,
            videoStudy: videoStudy,
            onFoldersChanged: onFoldersChanged,
            onProgramsChanged: onProgramsChanged,
            selectedProgramIds: selectedProgramIds,
            selectedFolderIds: selectedFolderIds,
            userInfo: userInfo,
            mainPageSort: mainPageSort,
            onFilterFolderIdSelect: onFilterFolderIdSelect,
            onFilterFolderNonIdSelect: onFilterFolderNonIdSelect,
            profileVideoStudyType: profileVideoStudyType,
            recentlyViewedVideoStudys: recentlyViewedVideoStudys,
          ),
        );
      },
    );
  }
}
