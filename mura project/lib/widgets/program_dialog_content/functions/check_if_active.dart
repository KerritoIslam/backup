
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';

void checkIfProgramActive(context, Program program, {Function()? actionIfInactive}) {
  if (program.isActive) {
    AppMethods.showToast(context, message: AppLanguage.notEditableProgramIsActiveWarning);
  } else {
    actionIfInactive?.call();
  }
}