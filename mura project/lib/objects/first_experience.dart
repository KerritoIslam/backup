import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';

enum FirstExperienceListType { group, personal }

extension FirstExperienceListTypeExtension on FirstExperienceListType {
  static FirstExperienceListType getFEListType(String? feListType) =>
      FirstExperienceListType.values.firstWhere((type) => type.name == feListType);
}

class FirstExperienceList {
  FirstExperienceListType feListType;
  List<FirstExperience>? firstExperienceList = [];

  FirstExperienceList({required this.feListType, this.firstExperienceList}) {
    firstExperienceList = firstExperienceList ?? [];
  }

  factory FirstExperienceList.fromMap(Map<String, dynamic> json) {
    List feList = json[AppConstants.firstExperienceList] ?? [];
    return FirstExperienceList(
        feListType: FirstExperienceListTypeExtension.getFEListType(json[AppConstants.feListType]),
        firstExperienceList: feList.map((fe) {
          if (fe.containsKey(AppConstants.endDateTime)) {
            return GroupProgramFirstExperience.fromMap(fe);
          } else {
            return PersonalProgramFirstExperience.fromMap(fe);
          }
        }).toList());
  }

  Map<String, dynamic> toMap() => {
        AppConstants.firstExperienceList: firstExperienceList?.map((fe) => fe.toMap()).toList(),
        AppConstants.feListType: feListType.name
      };

  bool get isGroup => feListType == FirstExperienceListType.group;
  bool get isPersonal => feListType == FirstExperienceListType.personal;

  FirstExperience _addNewFE(String userId) {
    late FirstExperience fe;
    if (isGroup) {
      fe = GroupProgramFirstExperience(userId: userId);
    } else {
      fe = PersonalProgramFirstExperience(userId: userId);
    }
    firstExperienceList!.add(fe);
    return fe;
  }

  void skipGroupFE(String userId) {
    GroupProgramFirstExperience? firstExpToUpdate =
        getFirstExpByUserId(userId) as GroupProgramFirstExperience?;
    firstExpToUpdate ??= _addNewFE(userId) as GroupProgramFirstExperience;
    firstExpToUpdate.endDateTime = TimeStamp.now();
    firstExpToUpdate.skipped = true;
  }

  void endGroupFE(String userId) {
    GroupProgramFirstExperience? firstExpToUpdate = 
      getFirstExpByUserId(userId) as GroupProgramFirstExperience?;
    firstExpToUpdate ??= _addNewFE(userId) as GroupProgramFirstExperience;
    firstExpToUpdate.endDateTime = TimeStamp.now();
  }

  void onPersonalPlanAccept(String userId) {
    PersonalProgramFirstExperience? firstExpToUpdate =
        getFirstExpByUserId(userId) as PersonalProgramFirstExperience?;
    firstExpToUpdate ??= _addNewFE(userId) as PersonalProgramFirstExperience;
    firstExpToUpdate.dateTimePlanAccepted = TimeStamp.now();
    firstExpToUpdate.numPreviousFEsUsed++;
  }

  void resetPersonalProgramFirstExperience(String userId) {
    PersonalProgramFirstExperience? firstExpToUpdate =
        getFirstExpByUserId(userId) as PersonalProgramFirstExperience?;
    firstExpToUpdate ??= _addNewFE(userId) as PersonalProgramFirstExperience;
    firstExpToUpdate.dateTimePlanAccepted = null;
  }

  FirstExperience? getFirstExpByUserId(String userId) {
    List<FirstExperience>? matched =
        firstExperienceList?.where((fe) => fe.userId == userId).toList();
    if (matched != null && matched.isNotEmpty) {
      return matched.first;
    } else {
      return null;
    }
  }

  bool hasFirstExperienceAvailableToUse(String userId) {
    FirstExperience? firstExpToUpdate = getFirstExpByUserId(userId);
    if (firstExpToUpdate != null) {
      return !firstExpToUpdate.isAlreadyCompleted;
    }
    return true;
  }

  void startFETimer(String userId, DateTime nextOccurrenceEndTime) {
    GroupProgramFirstExperience? firstExpToUpdate =
        getFirstExpByUserId(userId) as GroupProgramFirstExperience?;
    firstExpToUpdate ??= _addNewFE(userId) as GroupProgramFirstExperience;
    firstExpToUpdate.endDateTime =
        nextOccurrenceEndTime.add(Duration(minutes: AppConstants.firstExperienceLengthInMinutes));
  }

  DateTime? getFEEndTime(String userId) {
    if (isGroup) {
      GroupProgramFirstExperience? gFE =
          getFirstExpByUserId(userId) as GroupProgramFirstExperience?;
      return gFE?.endDateTime;
    } else if (isPersonal) {
      PersonalProgramFirstExperience? pFE =
          getFirstExpByUserId(userId) as PersonalProgramFirstExperience?;
      return pFE?.dateTimePlanAccepted;
    } else {
      return null;
    }
  }

  bool hasUserFinishedFE(String userId) {
    DateTime? fEEndTime = getFEEndTime(userId);
    return fEEndTime?.isBefore(DateTime.now()) ?? false;
  }
}

abstract class FirstExperience {
  FirstExperience({
    required this.userId,
  });

  String userId;

  factory FirstExperience.fromMap(Map<String, dynamic> json) =>
      throw UnimplementedError('fromMap method not implemented');

  Map<String, dynamic> toMap() => throw UnimplementedError('toMap method not implemented');

  bool get isAlreadyCompleted => throw UnimplementedError("isAlreadyCompleted not implemented");
}

class GroupProgramFirstExperience extends FirstExperience {
  GroupProgramFirstExperience({required super.userId, this.endDateTime, this.skipped = false});

  DateTime? endDateTime;
  bool skipped;

  @override
  factory GroupProgramFirstExperience.fromMap(Map<String, dynamic> json) {
    var dateJson = json[AppConstants.endDateTime];
    return GroupProgramFirstExperience(
        userId: json[AppConstants.userId],
        endDateTime: dateJson is Timestamp ? dateJson.toDate() : dateJson,
        skipped: json[AppConstants.skipped]);
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      AppConstants.userId: userId,
      AppConstants.endDateTime: endDateTime,
      AppConstants.skipped: skipped
    };
  }

  @override
  bool get isAlreadyCompleted => endDateTime != null && endDateTime!.isBefore(DateTime.now());
}

class PersonalProgramFirstExperience extends FirstExperience {
  PersonalProgramFirstExperience(
      {required super.userId, this.dateTimePlanAccepted, this.numPreviousFEsUsed = 0});

  DateTime? dateTimePlanAccepted;
  int numPreviousFEsUsed;

  @override
  factory PersonalProgramFirstExperience.fromMap(Map<String, dynamic> json) {
    var planAcceptedJson = json[AppConstants.dateTimePlanAccepted];
    return PersonalProgramFirstExperience(
        userId: json[AppConstants.userId],
        dateTimePlanAccepted:
            planAcceptedJson is Timestamp ? planAcceptedJson.toDate() : planAcceptedJson,
        numPreviousFEsUsed: json[AppConstants.numPreviousFEsUsed]);
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      AppConstants.userId: userId,
      AppConstants.dateTimePlanAccepted: dateTimePlanAccepted,
      AppConstants.numPreviousFEsUsed: numPreviousFEsUsed
    };
  }

  @override
  bool get isAlreadyCompleted =>
      dateTimePlanAccepted != null && dateTimePlanAccepted!.isBefore(TimeStamp.now());

  void resetUponReenter() {
    _increaseNumPreviousUsedIfDateIsAlreadySet();
    dateTimePlanAccepted = null;
  }

  void onPlanAccepted() => dateTimePlanAccepted = TimeStamp.now();

  void _increaseNumPreviousUsedIfDateIsAlreadySet() {
    if (dateTimePlanAccepted != null) {
      numPreviousFEsUsed++;
    }
  }
}
