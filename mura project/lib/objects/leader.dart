import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';

class Leader {
  Leader({this.title = "", this.firstName = "", this.middleInitial = "", this.lastName = ""});

  String title = "";
  String firstName = "";
  String middleInitial = "";
  String lastName = "";

  factory Leader.fromMap(Map<String, dynamic> json) {
    return Leader(
      title: json[AppConstants.title] ?? "",
      firstName: json[AppConstants.firstName] ?? "",
      middleInitial: json[AppConstants.middleInitial] ?? "",
      lastName: json[AppConstants.lastName] ?? "",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.title: title,
      AppConstants.firstName: firstName,
      AppConstants.middleInitial: middleInitial,
      AppConstants.lastName: lastName
    };
  }

  String? get leaderTitleString {
    switch (title) {
      case AppConstants.presidentLeader:
        return AppLanguage.president;
      case AppConstants.ceoLeader:
        return AppLanguage.ceo;
      case AppConstants.directorLeader:
        return AppLanguage.director;
      case AppConstants.managerLeader:
        return AppLanguage.manager;
      case AppConstants.coordinatorLeader:
        return AppLanguage.coordinator;
      case AppConstants.gradAssistantLeader:
        return AppLanguage.gradAssistant;
      case AppConstants.internLeader:
        return AppLanguage.intern;
    }
    return null;
  }
}
