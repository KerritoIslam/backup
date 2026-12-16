import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/buttons.dart';

class AccountStatusInfo extends StatelessWidget {
  const AccountStatusInfo(
      {super.key, required this.userInfo, this.title, this.subTitle});
  final UserInfo userInfo;
  final String? title;
  final String? subTitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(Dimensions.CARD_ROUNDING),
          bottomRight: Radius.circular(Dimensions.CARD_ROUNDING),
        ),
        color: AppColors.offWhite,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: title != null
                    ? "$title: "
                    : "${AppLanguage.accountStatus}: ",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: FontFamily.primary.name,
                  color: FontColor.black.color,
                  fontSize: FontSize.large.fontSize,
                ),
              ),
              if (title == null)
                AppLanguage.isFullAccess
                    ? TextSpan(
                        text: AppLanguage.fullAccess,
                  style: TextStyle(
                    fontFamily: FontFamily.primary.name,
                    color: FontColor.black.color,
                    fontWeight: FontWeight.normal,
                    fontSize: FontSize.large.fontSize,
                  ),
                      )
                    : TextSpan(
                        text: AppLanguage.restricted,
                        style: TextStyle(
                          fontFamily: FontFamily.primary.name,
                          color: FontColor.black.color,
                          fontWeight: FontWeight.normal,
                          fontSize: FontSize.large.fontSize,
                        ),
                      )
            ],
          ),
          textAlign: TextAlign.start,
        ),
        Space(spacing: Spacing.normal),
        if (AppLanguage.isFullAccess == false) ...[
          Row(
            children: const [
              Text(
                'Must Verify ID',
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
              Spacer(),
              BaseButton(
                text: AppLanguage.verifyID,
                width: 100,
                height: 30,
              ),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          Row(
            children: const [
              Text(
                'Must Complete Checklist',
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
              Spacer(),
              BaseButton(
                text: AppLanguage.checklist,
                width: 100,
                height: 30,
              ),
            ],
          ),
        ],
        Space(spacing: Spacing.normal),
      ]),
    );
  }
}
