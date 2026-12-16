import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';

String? commaDelimitedValidate(String? value, String fieldName) {
  int maxValues = AppConstants.maxPlusesFocuses;
  List<String> listValues = value != null ? value.split(",") : [];
  if (listValues.length > maxValues) {
    return AppLanguage.noMoreThanMaxValues(maxValues, fieldName);
  }
  if (_listContainsFirstExperience(listValues)) {
    return AppLanguage.programCreatePlusesFocusesFirstExperienceNotAllowed;
  }
  return null;
}

bool _listContainsFirstExperience(List<String> listValues) =>
  listValues.map((value) => value.toLowerCase().trim()).contains(AppLanguage.firstExperience.toLowerCase());