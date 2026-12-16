import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/unit.dart';

import '../controllers/app_preferences.dart';

class ModelInitializer{
  static of({required BuildContext context,required bool didInit}) async {
    if(didInit) return;
    final UserModel userModel = UserModel.of(context, listen: false);
    final trackModel = TrackModel.of(context, listen: false);

    userModel.userType = await AppPreferences.getAccountType() ?? "";
    userModel.userId = await AppPreferences.getUserId();
    userModel.title = await AppPreferences.getTitle();
    userModel.avatar = await AppPreferences.getAvatar();
    userModel.firstName = await AppPreferences.getFirstName() ?? "";
    userModel.middleInitial = await AppPreferences.getMiddleInitial() ?? "";
    userModel.lastName = await AppPreferences.getLastName() ?? "";
    userModel.basedInUS = await AppPreferences.getBasedInUS() ?? false;
    userModel.basedInCity = await AppPreferences.getBasedInCity() ?? "";
    userModel.basedInStateRegion = await AppPreferences.getBasedInStateRegion() ?? "";
    String? dateOfBirthString = await AppPreferences.getDateOfBirth();
    userModel.dateOfBirth = dateOfBirthString != null ? DateTime.parse(dateOfBirthString) : null;
    userModel.gender = await AppPreferences.getGender();
    userModel.isCertified = await AppPreferences.getIsCertified() ?? false;
    userModel.isVerified = await AppPreferences.getIsVerified() ?? false;
    await AppPreferences.getProfileRestrictionType().then((typeVal) async {
      if (typeVal != null && typeVal.isNotEmpty) {
        await AppPreferences.getProfileRestrictionImposedBy().then((imposedByVal) {
          if (imposedByVal != null && imposedByVal.isNotEmpty) {

            userModel.profileRestriction = ProfileRestriction(
              type: ProfileRestriction.typeFromString(typeVal),
              imposedBy: ProfileRestriction.imposedByFromString(imposedByVal)
            );
          }
        });
      }
    });
    userModel.isPrivate = await AppPreferences.getIsPrivate() ?? false;
    userModel.isMaster = await AppPreferences.getIsMaster() ?? false;

    trackModel.metric = await AppPreferences.getTrackScreenUnits();
    trackModel.userWeightUnit = trackModel.metric ? Unit(unit: UnitType.kg) : Unit(unit: UnitType.lb);
    trackModel.userWeight = await AppPreferences.getWeight() ?? 
      (trackModel.metric ? AppConstants.defaultUserWeightKg : AppConstants.defaultUserWeightLb);
  }
}