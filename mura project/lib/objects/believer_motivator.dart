import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';

class BelieverMotivator {
  BelieverMotivator({
    required this.userId,
    this.status = "",
    this.avatar = "",
    this.title = "",
    this.firstName = "",
    required this.believeTime,
    required this.isMotivator,
    required this.sex,
    required this.isChief,
    this.presence = false,
    this.relation = AppConstants.defaultRelation,
  });
  String userId;
  String avatar;
  String sex;
  String title;
  String status;
  String firstName;
  DateTime? believeTime;
  bool isMotivator;
  bool? isChief;
  bool presence;
  String relation;

  factory BelieverMotivator.fromMap(Map<String, dynamic> json) {
    return BelieverMotivator(
      userId: json[AppConstants.id],
      believeTime: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.believeTime]),
      isMotivator: json[AppConstants.isMotivator],
      isChief: json[AppConstants.isChief],
      relation: json[AppConstants.relation] ?? AppConstants.defaultRelation,
      sex: json[AppConstants.gender] ?? "m",
    );
  }

  void updateFromUserInfo(Map<String, dynamic> json) {
    avatar = json[AppConstants.avatar] ?? "";
    status = json[AppConstants.status] ?? "";
    title = json[AppConstants.title] ?? "";
    firstName = json[AppConstants.firstName] ?? "";
    presence = json[AppConstants.presence] ?? false;
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.id: userId,
      AppConstants.gender:sex,
      AppConstants.believeTime: believeTime,
      AppConstants.isMotivator: isMotivator,
      AppConstants.isChief: isChief,
      AppConstants.relation: relation,
    };
  }

  String get titleAndNameString {
    return "${titleString ?? ""}${titleString != null && titleString!.isNotEmpty ? " " : ""}$firstName";
  }

  String? get titleString {
    switch (title) {
      case AppConstants.drTitle:
        return AppLanguage.drTitleAbbreviated;
      case AppConstants.coachTitle:
        return AppLanguage.coachTitleAbbreviated;
      case AppConstants.senseiTitle:
        return AppLanguage.senseiTitleAbbreviated;
      case AppConstants.noneTitle:
        return "";
      default:
        return "";
    }
    // return null;
  }

  static BelieverMotivator testMotivator({id, name, isChief}) {
    return BelieverMotivator(
      userId: id,
      avatar: "",
      status: "",
      sex:"",
      title: AppConstants.coachTitle,
      firstName: name,
      believeTime: TimeStamp.now().subtract(Duration(days: 1)),
      isMotivator: true,
      isChief: isChief,
      presence: false,
    );
  }
}
