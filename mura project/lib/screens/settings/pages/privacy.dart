import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/widgets/social_row/social_card/functions/launch_url.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class PrivacyPage extends StatefulWidget {
  const PrivacyPage(
      {super.key, required this.userInfo});
  final UserInfo userInfo;

  @override
  State<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends State<PrivacyPage> {
  @override
  Widget build(BuildContext context) {
    return BasePage(
        padding: EdgeInsets.only(
          top: Dimensions.XXLARGE_MARGIN,
        ),
        leftAction: LeftAction.back,
        title: AppLanguage.privacy,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _settingsCategory(
                icon: Icons.supervisor_account_rounded,
                AppLanguage.limitVillagers,
                isUnlocked: true, onTap: () {
              Navigation.goToLimitVillagersPage(context,
                  currentUserInfo: widget.userInfo);
            }),
            _settingsCategory(
                icon: Icons.policy,
                AppLanguage.policy,
                isUnlocked: true,
                isExternal: true,
                onTap: () =>
                    launchWebViewUrl(context, url: "www.mura.fit/privacy")),
            Space(spacing: Spacing.ambitious),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [SignOutButton()],
            ),
            Space(),
          ],
        ));
  }

  _settingsCategory(String title,
      {VoidCallback? onTap,
      isUnlocked = false,
      Widget? trailing,
      IconData? icon,
      bool isExternal = false,
      bool isProfile = false}) {
    return SectionContainer(
      onTap: onTap,
      height: 45,
      rounding: BorderRadius.all(Radius.zero),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null)
            isProfile
                ? ImageIcon(
                    AssetImage(Assets.home_profile_icon),
                    color: AppColors.feintDark,
                  )
                : Icon(
                    icon,
                    color: AppColors.feintDark,
                  ),
          Space(),
          TextDisplay(
              text: title,
              fontSize: FontSize.xlarge,
              fontWeight: FontWeight.w600),
          if (!isUnlocked) ...[
            Space(
              spacing: Spacing.small,
            ),
            Icon(
              Icons.lock_rounded,
              color: AppColors.feintDark,
            ),
          ],
          Space(
            spacing: Spacing.ambitious,
          ),
          if (trailing == null)
            Icon(
              isExternal ? Icons.open_in_new : Icons.arrow_forward_ios_rounded,
              color: AppColors.feintDark,
            ),
          if (trailing != null) trailing
        ],
      ),
    );
  }
}
