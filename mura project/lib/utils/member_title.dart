import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';

enum MemberTitle {
  dr,
  sensei,
  coach,
  professor,
  chef,
  none;

  factory MemberTitle.fromString(String memberTitle) {
    switch (memberTitle) {
      case AppConstants.drTitle:
        return MemberTitle.dr;
      case AppConstants.senseiTitle:
        return MemberTitle.sensei;
      case AppConstants.coachTitle:
        return MemberTitle.coach;
      case AppConstants.professorTitle:
        return MemberTitle.professor;
      case AppConstants.chefTitle:
        return MemberTitle.chef;
      case AppConstants.noneTitle:
      default:
        return MemberTitle.none;
    }
  }

  String get humanReadable {
    switch (this) {
      case dr:
        return AppLanguage.drTitleAbbreviated;
      case sensei:
        return AppLanguage.senseiTitleAbbreviated;
      case coach:
        return AppLanguage.coachTitleAbbreviated;
      case professor:
        return AppLanguage.professorAbbreviated;
      case chef:
        return AppLanguage.chefAbbreviated;
      case none:
        return "";
      default:
        return "";
    }
  }

  String get humanFullReadableTitle {
    switch (this) {
      case dr:
        return AppLanguage.drTitle;
      case sensei:
        return AppLanguage.senseiTitle;
      case coach:
        return AppLanguage.coachTitle;
      case professor:
        return AppLanguage.professorTitle;
      case chef:
        return AppLanguage.chefTitle;
      case none:
        return AppLanguage.noneTitle;
    }
  }
}
