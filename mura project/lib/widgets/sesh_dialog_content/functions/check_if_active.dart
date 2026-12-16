
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';

void checkIfSeshEdit(context, bool isEdit ,{Function()? actionIfInactive}) {
  if (isEdit) {
    AppMethods.showToast(context, message: AppLanguage.notEditableSeshIsActiveWarning);
  } else {
    actionIfInactive?.call();
  }
}