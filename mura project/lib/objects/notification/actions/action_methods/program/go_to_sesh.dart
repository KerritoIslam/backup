import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';


void goToSesh(BuildContext context, Map<String, dynamic>? actionArguments) async {
  if ((actionArguments?.containsKey(AppConstants.seshId) ?? false) && (actionArguments?.containsKey(AppConstants.seshTitle) ?? false)) {
    Navigation.goToSeek(context, seshId: actionArguments![AppConstants.seshId], prefillSearch: actionArguments[AppConstants.seshTitle]);
  }
}