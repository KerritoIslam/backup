import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/widgets/dialogs/program_agenda_pu.dart';

void goToProgram(BuildContext context, Map<String, dynamic>? actionArguments) async {
  debugPrint('$actionArguments');
  if (actionArguments?.containsKey(AppConstants.programId) ?? false) {
    programAgendaSlidingPopUp(context, programId: actionArguments![AppConstants.programId]);
  }
}
