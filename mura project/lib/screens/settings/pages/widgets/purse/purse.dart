import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';

import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/settings/pages/widgets/purse/widgets/bank_card.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';

import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class PurseProfile extends StatefulWidget {
  final UserInfo userInfo;
  const PurseProfile({super.key, required this.userInfo});

  @override
  State<PurseProfile> createState() => _PurseProfileState();
}

class _PurseProfileState extends State<PurseProfile> {
  late final ScrollController _scrollController;

  @override
  initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
        leftAction: LeftAction.back,
        title: AppLanguage.purse,
        onAppbarTap: () => _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            ),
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
            TextDisplay(
              text: AppLanguage.currentPrograms,
              fontWeight: FontWeight.bold,
              fontSize: FontSize.normalPlus,
            ),
            Space(spacing: Spacing.small),
            Container(
              padding: EdgeInsets.only(top: 8, left: 8, right: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(
                  Radius.circular(Dimensions.CARD_ROUNDING),
                ),
                color: AppColors.offWhite,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 2,
                          child: RichText(
                            textAlign: TextAlign.start,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "title",
                                  style: TextStyle(
                                    fontFamily: FontFamily.primary.name,
                                    color: FontColor.black.color,
                                    fontWeight: FontWeight.normal,
                                    fontSize: FontSize.large.fontSize,
                                  ),
                                ),
                                WidgetSpan(
                                  child: Space(
                                    spacing: Spacing.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Space(
                          spacing: Spacing.normal,
                        ),
                        Expanded(
                          child: TextDisplay(
                            text: "sub",
                            fontFamily: FontFamily.primary,
                            fontColor: FontColor.black,
                            fontWeight: FontWeight.normal,
                            fontSize: FontSize.large,
                          ),
                        ),
                        Space(
                          spacing: Spacing.normal,
                        ),
                        Expanded(
                          flex: 3,
                          child: SignupInput(
                            readOnly: true,
                            border: OutlineInputBorder(
                                borderSide: BorderSide(color: AppColors.white),
                                borderRadius: BorderRadius.all(
                                    Radius.circular(Dimensions.CARD_ROUNDING))),
                            height: 34,
                            hintText: AppLanguage.relationship,
                            initText: "text",
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(12),
                            ],
                            textAlign: TextAlign.start,
                            onChanged: (value) {},
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Space(
              spacing: Spacing.normal,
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "${AppLanguage.dormancyperiod}: ",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: FontFamily.primary.name,
                                color: FontColor.black.color,
                                fontSize: FontSize.large.fontSize,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.start,
                      ),
                      Space(spacing: Spacing.normal),
                      TextDisplay(
                        text: AppLanguage.dormancyperiodSubTitle,
                      ),
                      Space(spacing: Spacing.normal),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "${AppLanguage.charge}: ",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: FontFamily.primary.name,
                                color: FontColor.black.color,
                                fontSize: FontSize.large.fontSize,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.start,
                      ),
                      Space(spacing: Spacing.normal),
                      TextDisplay(
                        text: AppLanguage.chargeSubTitle,
                      ),
                      Space(spacing: Spacing.normal),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "${AppLanguage.fee}: ",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: FontFamily.primary.name,
                                color: FontColor.black.color,
                                fontSize: FontSize.large.fontSize,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.start,
                      ),
                      Space(spacing: Spacing.normal),
                      TextDisplay(
                        text: AppLanguage.feeSubTitle,
                      ),
                      Space(spacing: Spacing.normal),
                    ])),
            Space(
              spacing: Spacing.normal,
            ),
            BankCard(),
             Space(
              spacing: Spacing.large,
            ),
          ],
        ));
  }
}
