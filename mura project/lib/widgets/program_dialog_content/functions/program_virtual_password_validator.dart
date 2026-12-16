import 'package:mura/miscellaneous/constants/app_language.dart';

String? virtualPasswordValidator(String? value) {
  if (value!.isEmpty) {
    return null;
  }
  if (value.length < 4) {
    return AppLanguage.passError;
  } else if (value.length > 20) {
    return AppLanguage.passMaxError;
  }
  return null;
}
