import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';


void goToProfile(BuildContext context, Map<String, dynamic>? actionArguments) async {
    Navigation.openProfile(context, userId: actionArguments![AppConstants.userId],startPageIndex: 0);
}