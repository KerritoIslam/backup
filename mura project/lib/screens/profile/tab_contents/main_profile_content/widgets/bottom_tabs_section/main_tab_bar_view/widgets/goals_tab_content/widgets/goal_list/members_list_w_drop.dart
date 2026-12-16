import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'goals_tab_member_list.dart';

memberListWithDropdown({bool withDropdown = true, required UserType? userType}){
    return [
      _subheader(
          child: Row(
            children: const [
              Space(spacing: Spacing.small,),
              TextDisplay(
                text: "${AppLanguage.branch}:",
              ),
              Space(),
              CustomDropDown(options: [],),
            ],
          )
      ),
      Expanded(
          child: Padding(
              padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN, horizontal: Dimensions.THIN_MARGIN),
              child: GoalsTabMemberList(userType: userType,)
          )
      )
    ];
  }

  Widget _subheader({Widget? child}){
    return GlassContainer(
        rounding: BorderRadius.zero,
        width: double.infinity,
        height: 30,
        child: child
    );
  }