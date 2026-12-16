import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/settings/pages/widgets/account/widgets/accout_status.dart';
import 'package:mura/screens/settings/pages/widgets/account/widgets/additional_info.dart';
import 'package:mura/screens/settings/pages/widgets/account/widgets/basic_information.dart';
import 'package:mura/screens/settings/pages/widgets/account/widgets/motivators_info.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/space.dart';

class ProfileInformation extends StatefulWidget {
  final UserInfo userInfo;
  const ProfileInformation({super.key, required this.userInfo});

  @override
  State<ProfileInformation> createState() => _ProfileInformationState();
}

class _ProfileInformationState extends State<ProfileInformation> {
  late UserInfo currentUserInfo;
  bool viewHasLoaded = false;
  late Database database;
  late UserModel userModel;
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
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    currentUserInfo = widget.userInfo;
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return BasePage(
        padding: EdgeInsets.only(
          left: Dimensions.SLIM_NORMAL_MARGIN,
          right: Dimensions.SLIM_NORMAL_MARGIN,
        ),
        onAppbarTap: () => _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          ),
        leftAction: LeftAction.back,
        title: AppLanguage.profile,
        child: ListView(
          controller: _scrollController,
          children: [
            Space(
              spacing: Spacing.large,
            ),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(Dimensions.CARD_ROUNDING),
                  topRight: Radius.circular(Dimensions.CARD_ROUNDING),
                ),
                color: AppColors.offWhite,
              ),
              child: Center(
                  child: Icon(
                accountTypes.firstWhere(
                  (type) => type['value'] == widget.userInfo.userType,
                  orElse: () => accountTypes[0],
                )['icon'],

                size: 50,
                color: AppColors.mainAccent,
              )),
            ),
            AccountStatusInfo(
              userInfo: widget.userInfo,
            ),
            Space(spacing: Spacing.normal),
            AdditionalInformation(
                userInfo: widget.userInfo,
                onDegreesUpdated: (List<Degree> updatedDegrees) {
                  setState(() {
                    currentUserInfo.credentials!.degrees = updatedDegrees;
                  });
                }),
            Space(spacing: Spacing.normal),
            ProfileBasicInfo(userinfo: widget.userInfo),
            Space(spacing: Spacing.normal),
            MotivatorsInfo(
              userInfo: widget.userInfo,
            ),
            Space(spacing: Spacing.large),
          ],
        ));
  }
}
