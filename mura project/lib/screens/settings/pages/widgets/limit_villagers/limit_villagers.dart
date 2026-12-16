import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/settings/pages/widgets/alerts/widgets/alert_row.dart';
import 'package:mura/screens/settings/pages/widgets/alerts/widgets/alert_setting_row.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class LimitVillaggers extends StatefulWidget {
  final UserInfo userInfo;
  const LimitVillaggers({super.key, required this.userInfo});

  @override
  State<LimitVillaggers> createState() => _LimitVillaggersState();
}

class _LimitVillaggersState extends State<LimitVillaggers> {

  late final ScrollController _scrollController;

  @override
  initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
        onAppbarTap: () => _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          ),
        leftAction: LeftAction.back,
        title: AppLanguage.limitVillagers,
        child: ListView(
          controller: _scrollController,
          padding: EdgeInsets.only(
            left: Dimensions.SLIM_NORMAL_MARGIN,
            right: Dimensions.SLIM_NORMAL_MARGIN,
          ),
          children: [
            Space(
              spacing: Spacing.large,
            ),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(
                  Radius.circular(Dimensions.CARD_ROUNDING),
                ),
                color: AppColors.offWhite,
              ),
              child: Column(
                children: [
                  _settingsCategory(
                    AppLanguage.profileView,
                    isUnlocked: true,
                    isProfileView: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ChoiceChip(
                          label: Text(AppLanguage.public),
                          selected: !widget.userInfo.isPrivate,
                          selectedColor: AppColors.mainAccent,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                widget.userInfo.isPrivate = false;
                              });
                            }
                          },
                        ),
                        Space(spacing: Spacing.small),
                        ChoiceChip(
                          selectedColor: AppColors.mainAccent,
                          label: Text(AppLanguage.private),
                          selected: widget.userInfo.isPrivate,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                widget.userInfo.isPrivate = true;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  if (widget.userInfo.isPrivate)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: const [
                        TextDisplay(
                          text: AppLanguage.onlyMotivatorsAndFollowersCanSeeAS,
                        ),
                        TextDisplay(
                          text: AppLanguage.onlyMotivatorsCanSeeUpcoming,
                        ),
                        TextDisplay(
                          text: AppLanguage
                              .onlyMotivatorsAndFollowersCanSeeMotivatorFollowerList,
                        ),
                        TextDisplay(
                          text: AppLanguage.followsComeInAsRequest,
                        ),
                        TextDisplay(
                          text: AppLanguage.publicPrivacyDisabled,
                        ),
                        Space(),
                      ],
                    ),

                  _settingsCategory(AppLanguage.acceptingBelievers,
                        isUnlocked: true,
                        trailing: Switch(
                          activeColor: AppColors.mainAccent,
                          value: !widget.userInfo.userNotAcceptingBelievers,
                          onChanged: _onChangeNotAcceptingBelievers,
                        )),
                  _settingsCategory(AppLanguage.acceptingMotivatorRequests,
                        isUnlocked: true,
                        trailing: Switch(
                          activeColor: AppColors.mainAccent,
                          value: !widget.userInfo.userNotAcceptingMotivators,
                          onChanged: _onChangeNotAcceptingMotivators,
                        )),
                ],
              ),
            ),
            Space(
              spacing: Spacing.large,
            ),
            AlertRow(),
            AlertSettingRow(
                title: AppLanguage.canSeeMyAS, isFollowersSettings: true),
            AlertSettingRow(
                title: AppLanguage.canSeeMyUpcoming, isFollowersSettings: true),
            AlertSettingRow(
                title: AppLanguage.canSeeMotivatorFollowerList,
                isFollowersSettings: true),
            AlertSettingRow(
                title: AppLanguage.canInitiatePChat, isFollowersSettings: true),
            Space(
              spacing: Spacing.normal,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: const [
                BaseButton(
                  text: AppLanguage.save,
                  width: 100,
                  height: 30,
                ),
                Space(spacing: Spacing.small),
                BaseButton(
                  text: AppLanguage.revert,
                  color: AppColors.red,
                  width: 100,
                  height: 30,
                ),
              ],
            ),
            Space(spacing: Spacing.large),
          ],
        ));
  }

  _settingsCategory(String title,
      {VoidCallback? onTap,
      isUnlocked = false,
      Widget? trailing,
      IconData? icon,
      bool isProfileView = false,
      bool isProfile = false}) => GestureDetector(
      onTap: onTap,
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
          SizedBox(
            width: isProfileView
                ? MediaQuery.of(context).size.width * 0.4
                : MediaQuery.of(context).size.width * 0.7,
            child: TextDisplay(
                text: title,
                fontSize: FontSize.xlarge,
                fontWeight: FontWeight.w600),
          ),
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
              Icons.arrow_forward_ios_rounded,
              color: AppColors.feintDark,
            )
          else trailing
        ],
      ),
    );

  void _onChangeNotAcceptingBelievers(bool value) async {
    final database = Database(userId: widget.userInfo.userId);
    await database.updateUserbelieverAcceptPreference(
        notAcceptingbelievers: !value, userId: widget.userInfo.userId)
        .then((_) {    
          setState(() {
            widget.userInfo.userNotAcceptingBelievers = !value;
          });
          AppMethods.showToast(context, message: AppLanguage.preferencesUpdated);
    });
  }

  void _onChangeNotAcceptingMotivators(bool value) async {
    final database = Database(userId: widget.userInfo.userId);
    await database.updateUserMotivatorRequestAcceptPreference(
        notAcceptingMotivatorRequests: !value, userId: widget.userInfo.userId)
        .then((_) {
          setState(() {
            widget.userInfo.userNotAcceptingMotivators = !value;
          });
          AppMethods.showToast(context, message: AppLanguage.preferencesUpdated);
        });
  }
}
