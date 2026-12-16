import 'package:mura/miscellaneous/constants/app_constants.dart';

enum RestrictionType { full, village, seek }

enum RestrictionImposedBy {
  mura,
  self,
}

class ProfileRestriction {
  ProfileRestriction({required this.type, required this.imposedBy});

  RestrictionType type;
  RestrictionImposedBy imposedBy;

  factory ProfileRestriction.fromMap(Map<String, dynamic> json) {
    return ProfileRestriction(
      type: typeFromString(json[AppConstants.restrictionType]),
      imposedBy: imposedByFromString(json[AppConstants.restrictionImposedBy]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.restrictionType: type.name,
      AppConstants.restrictionImposedBy: imposedBy.name
    };
  }

  static RestrictionType typeFromString(String typeString) {
    if (typeString == RestrictionType.full.name) {
      return RestrictionType.full;
    } else if (typeString == RestrictionType.village.name) {
      return RestrictionType.village;
    } else if (typeString == RestrictionType.seek.name) {
      return RestrictionType.seek;
    } else {
      return RestrictionType.full;
    }
  }

  static RestrictionImposedBy imposedByFromString(String imposedByString) {
    if (imposedByString == RestrictionImposedBy.mura.name) {
      return RestrictionImposedBy.mura;
    } else if (imposedByString == RestrictionImposedBy.self.name) {
      return RestrictionImposedBy.self;
    } else {
      return RestrictionImposedBy.mura;
    }
  }
}


// Calender Scroll to Top Object
class CalenderNotifierObject {
  CalenderNotifierObject({required this.scrollToTop, required this.isCalender, required this.isCurrentMonth});

  bool scrollToTop;
  bool isCalender;
  bool isCurrentMonth;

  bool get canTopOpen => scrollToTop && isCalender && isCurrentMonth;

  bool get canScrollToMonth => scrollToTop && isCalender;
}