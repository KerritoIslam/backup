import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/settings/pages/widgets/account/widgets/dynamic_text_fields.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/text_display.dart';

class AreaOfSpecialtyProfile extends StatelessWidget {
  const AreaOfSpecialtyProfile({super.key, required this.userInfo});
  final UserInfo userInfo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextDisplay(
          text: AppLanguage.areaOfSpecialty,
          fontWeight: FontWeight.bold,
          fontSize: FontSize.normalPlus,
        ),
        DynamicTextFieldsProfile(
          multIndex: 1,
          title: _title(),
          isAreaOfSpecialty: true,
          scrollController: ScrollController(),
          maxTextFieldsLength: 15,
          onChanged: (values, index) => {},
          onTap: (value) {},
          onChangedYear: (value, index) {},
          buildGridView: true,
          increaseVisibility: true,
          dropDownButtonEnabled: false,
          hintText: AppLanguage.areaOfSpecialty,
          hintList: (userInfo.userType == AppConstants.trainer
              ? AppLanguage.trainerAreasOfSpecialty
              : AppLanguage.expertAreasOfSpecialty),
          degrees: userInfo.areaOfSpecialty ?? [],
        ),
      ],
    );
  }

  Widget _title() {
    return CustomDropDown(
        selectedItemColor: FontColor.white,
        borderColor: AppColors.mainAccent,
        options: AppLanguage.titles,
        values: AppConstants.titles,
        initialValue: userInfo.title,
        defaultValue: AppConstants.noneTitle,
        height: 34,
        width: double.infinity,
        disabledValues: const [],
        color: AppColors.mainAccent,
        iconColor: AppColors.white,
        onChanged: (value) {});
  }
}