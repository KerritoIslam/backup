import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/family_desc_buttons_row.dart';
import 'package:mura/widgets/space.dart';
import '../../../miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/buttons.dart';
import '../../../models/signup_model.dart';
import 'package:mura/widgets/space.dart' as sp;
import '../widgets/signup_template.dart';

class AccountType extends StatefulWidget {
  AccountType({
    required this.onNext,
  });

  final VoidCallback onNext;

  @override
  _AccountTypeState createState() => _AccountTypeState();
}

class _AccountTypeState extends State<AccountType> {
  int _selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final signupModel = SignupModel.of(context);
    List<Map<String, dynamic>> accountTypes = [
      {
        'icon': Icons.location_city_rounded,
        'text': AppLanguage.business,
        'value': AppConstants.business
      },
      {
        'icon': Icons.school_rounded,
        'text': AppLanguage.expert,
        'value': AppConstants.expert
      },
      {
        'icon': Icons.family_restroom_rounded,
        'text': AppLanguage.family,
        'value': AppConstants.family
      },
      {
        'icon': Icons.person_rounded,
        'text': AppLanguage.individual,
        'value': AppConstants.individual
      },
      {
        'icon': Icons.fitness_center_rounded,
        'text': AppLanguage.trainer,
        'value': AppConstants.trainer
      },
    ];
    return SignupTemplate(
      showTitle: false,
      title: "",
      content: [
        Expanded(
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                top: signupModel.showNavigation
                    ? 0
                    : MediaQuery.of(context).size.height,
                left: 0,
                right: 0,
                child: Align(
                  alignment: Alignment.center,
                  child: _accountTypeDetails(accountTypes, signupModel),
                ),
              ),
              if (!signupModel.showNavigation)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 30,
                  child: TextDisplay(
                    text: AppLanguage.selectAccountType,
                    textAlign: TextAlign.center,
                    fontSize: FontSize.huge,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              AnimatedOpacity(
                opacity: signupModel.showNavigation ? 0.0 : 1.0,
                duration: Duration(milliseconds: 500),
                child: ClipRRect(
                  child: OverflowBox(
                    maxWidth: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: accountTypes.map((accountType) {
                        bool isSelected =
                            accountTypes.indexOf(accountType) == _selectedIndex;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedIndex =
                                      accountTypes.indexOf(accountType);
                                });
                              },
                              child: Icon(
                                accountType['icon'],
                                size: MediaQuery.of(context).size.width * .2,
                                color: isSelected
                                    ? AppColors.mainAccent
                                    : AppColors.feintDark,
                              ),
                            ),
                            Space(
                              spacing: Spacing.xxxlarge,
                            ),
                            Space(
                              spacing: Spacing.xxxlarge,
                            ),
                            Space(
                              spacing: Spacing.xxxlarge,
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
              if (!signupModel.showNavigation && _selectedIndex != -1)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 30),
                    child: BaseButton(
                      color: AppColors.mainAccent,
                      height: 40,
                      onTap: () {
                        if (_selectedIndex != null) {
                          signupModel.showNavigation = true;
                        }
                        signupModel.accountType =
                            accountTypes[_selectedIndex]['value'];
                      },
                      text:
                          "Select ${_selectedIndex != null ? accountTypes[_selectedIndex]['text'] : ''}",
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _accountTypeDetails(
      List<Map<String, dynamic>> accountTypes, SignupModel signupModel) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.LARGE_MARGIN),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          AnimatedOpacity(
            opacity: signupModel.showNavigation ? 1.0 : 0.0,
            duration: Duration(milliseconds: 500),
            child: Column(
              children: [
                AnimatedScale(
                  scale: signupModel.showNavigation ? 1.0 : 0.5,
                  duration: Duration(milliseconds: 500),
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.center,
                        child: AnimatedScale(
                            scale: signupModel.showNavigation ? 1.0 : 0.5,
                            duration: Duration(milliseconds: 500),
                            child: Icon(
                              accountTypes[_selectedIndex == -1 ? 0 : _selectedIndex]['icon'],
                              shadows: <Shadow>[
                                Shadow(
                                  color: AppColors.black.withOpacity(0.4),
                                  blurRadius: 15.0,
                                  offset: Offset(0, 30),
                                )
                              ],
                              size: 140,
                              color: AppColors.white,
                            )),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 25,
                        child: TextDisplay(
                          textAlign: TextAlign.center,
                          fontSize: FontSize.xhuge,
                          text: accountTypes[_selectedIndex == -1 ? 0 :_selectedIndex]['text'],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Space(
                  spacing: Spacing.large,
                ),
                Divider(
                  color: AppColors.white,
                  thickness: 3,
                ),
                Space(
                  spacing: Spacing.large,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: TextDisplay(
                    fontColor: FontColor.primary,
                    text: getDescription(accountTypes[_selectedIndex == -1 ? 0 : _selectedIndex]['value']),
                    textAlign: TextAlign.justify,
                    fontSize: FontSize.large,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String getDescription(String accountType) {
    switch (accountType) {
      case AppConstants.business:
        return AppLanguage.businessDesc;
      case AppConstants.expert:
        return AppLanguage.expertDesc;
      case AppConstants.family:
        return AppLanguage.familyDesc;
      case AppConstants.individual:
        return AppLanguage.individualDesc;
      case AppConstants.trainer:
        return AppLanguage.trainerDesc;
      default:
        return "";
    }
  }
}
