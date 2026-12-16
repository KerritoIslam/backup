import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/first_experience.dart';
import 'package:mura/objects/frequency.dart';
import 'package:mura/objects/sesh_program.dart';

void main() {
  late FirstExperienceList feList;

  group('Empty list setup', () {
    test('Newly initialized object', () {
      feList =
          FirstExperienceList(feListType: FirstExperienceListType.personal);
      expect(feList.firstExperienceList, []);
    });

    test('fromMap group list', () {
      feList = FirstExperienceList(feListType: FirstExperienceListType.group);
      Timestamp testTimestamp =
          Timestamp.fromMillisecondsSinceEpoch(1621339200000);
      Map<String, dynamic> json = {
        AppConstants.feListType: "group",
        AppConstants.firstExperienceList: [
          {
            AppConstants.userId: "1234",
            AppConstants.endDateTime: testTimestamp,
            AppConstants.skipped: false
          }
        ]
      };
      FirstExperienceList list = FirstExperienceList.fromMap(json);
      expect(list.firstExperienceList!.length, 1);
      expect(list.firstExperienceList![0].runtimeType,
          GroupProgramFirstExperience);
    });

    test('fromMap personal list', () {
      feList =
          FirstExperienceList(feListType: FirstExperienceListType.personal);
      Timestamp testTimestamp =
          Timestamp.fromMillisecondsSinceEpoch(1621339200000);
      Map<String, dynamic> json = {
        AppConstants.feListType: "personal",
        AppConstants.firstExperienceList: [
          {
            AppConstants.userId: "1234",
            AppConstants.dateTimePlanAccepted: testTimestamp,
            AppConstants.numPreviousFEsUsed: 2
          }
        ]
      };
      FirstExperienceList list = FirstExperienceList.fromMap(json);
      expect(list.firstExperienceList!.length, 1);
      expect(list.firstExperienceList!.first.runtimeType,
          PersonalProgramFirstExperience);
    });

    test('toMap group', () {
      feList = FirstExperienceList(feListType: FirstExperienceListType.group);
      DateTime expectedDate = DateTime(2021, 5, 18, 7);
      Map<String, dynamic> json = {
        AppConstants.feListType: "group",
        AppConstants.firstExperienceList: [
          {
            AppConstants.userId: "1234",
            AppConstants.endDateTime: expectedDate,
            AppConstants.skipped: false
          },
        ]
      };
      FirstExperienceList list = FirstExperienceList.fromMap(json);
      Map<String, dynamic> mapped = list.toMap();
      expect(mapped, json);
    });

    test('toMap personal', () {
      feList =
          FirstExperienceList(feListType: FirstExperienceListType.personal);
      DateTime expectedDate = DateTime(2021, 5, 18, 7);
      Map<String, dynamic> json = {
        AppConstants.feListType: "personal",
        AppConstants.firstExperienceList: [
          {
            AppConstants.userId: "1234",
            AppConstants.dateTimePlanAccepted: expectedDate,
            AppConstants.numPreviousFEsUsed: 2
          }
        ]
      };
      FirstExperienceList list = FirstExperienceList.fromMap(json);
      Map<String, dynamic> mapped = list.toMap();
      expect(mapped, json);
    });
  });

  group('Populated list setup', () {
    DateTime testDate = DateTime(2023, 6, 1, 1, 1, 1);

    test('getFirstExpByUserId', () {
      GroupProgramFirstExperience gFE =
          GroupProgramFirstExperience(userId: "1234", endDateTime: testDate);
      FirstExperienceList feGroupList = FirstExperienceList(
          feListType: FirstExperienceListType.group,
          firstExperienceList: [gFE]);
      PersonalProgramFirstExperience pFE =
          PersonalProgramFirstExperience(userId: "5678", numPreviousFEsUsed: 2);
      FirstExperienceList fePersonalList = FirstExperienceList(
          feListType: FirstExperienceListType.personal,
          firstExperienceList: [pFE]);
      GroupProgramFirstExperience? gFe = feGroupList.getFirstExpByUserId("1234")
          as GroupProgramFirstExperience?;
      PersonalProgramFirstExperience? pFe = fePersonalList
          .getFirstExpByUserId("5678") as PersonalProgramFirstExperience?;
      expect(gFe?.endDateTime, testDate);
      expect(pFe?.numPreviousFEsUsed, 2);
      expect(gFe?.endDateTime, testDate);
      expect(pFe?.numPreviousFEsUsed, 2);
      expect(fePersonalList.getFirstExpByUserId("7891"), null);
    });
  });

  group("Group fe list", () {
    DateTime testDate = DateTime(2023, 6, 1, 1, 1, 1);
    late FirstExperienceList feGroupList;
    setUp(() {
      GroupProgramFirstExperience gFE =
          GroupProgramFirstExperience(userId: "1234", endDateTime: testDate);
      feGroupList = FirstExperienceList(
          feListType: FirstExperienceListType.group,
          firstExperienceList: [gFE]);
    });

    test('skipGroupFE experience already exists', () {
      String userId = "1234";
      GroupProgramFirstExperience? gFe = feGroupList.getFirstExpByUserId(userId)
          as GroupProgramFirstExperience?;
      expect(gFe?.skipped, false);
      feGroupList.skipGroupFE(userId);
      expect(gFe?.skipped, true);
    });

    test('skipGroupFE experience doesnt exist', () {
      String userId = "7891";
      GroupProgramFirstExperience? gFe = feGroupList.getFirstExpByUserId(userId)
          as GroupProgramFirstExperience?;
      feGroupList.skipGroupFE(userId);
      gFe = feGroupList.getFirstExpByUserId(userId)
          as GroupProgramFirstExperience?;
      expect(gFe?.skipped, true);
    });

    test('Group hasFirstExperience available to use', () {
      String userId1 = "1234";
      expect(feGroupList.hasFirstExperienceAvailableToUse(userId1), true);
      feGroupList.skipGroupFE(userId1);
      Future.delayed(Duration(seconds: 1)).then((value) {
        expect(feGroupList.hasFirstExperienceAvailableToUse(userId1), false);
      });
      String userIdNotInList = "7890";
      expect(
          feGroupList.hasFirstExperienceAvailableToUse(userIdNotInList), true);
    });
  });

  group("Personal fe list", () {
    late FirstExperienceList fePersonalList;

    setUp(() {
      PersonalProgramFirstExperience pFE =
          PersonalProgramFirstExperience(userId: "5678", numPreviousFEsUsed: 2);
      fePersonalList = FirstExperienceList(
          feListType: FirstExperienceListType.personal,
          firstExperienceList: [pFE]);
    });

    test('onPersonalPlanAccept experience doesnt exist', () {
      String userId = "7891";
      fePersonalList.onPersonalPlanAccept(userId);
      PersonalProgramFirstExperience? persFE = fePersonalList
          .getFirstExpByUserId(userId) as PersonalProgramFirstExperience?;
      expect(persFE != null, true);
      expect(persFE?.numPreviousFEsUsed, 1);
    });

    test('onPersonalPlanAccept experience does exist', () {
      String userId = "5678";
      fePersonalList.onPersonalPlanAccept(userId);
      PersonalProgramFirstExperience? persFE = fePersonalList
          .getFirstExpByUserId(userId) as PersonalProgramFirstExperience?;
      expect(persFE?.numPreviousFEsUsed, 3);
      expect(persFE?.dateTimePlanAccepted != null, true);
    });

    test('resetPersonalPlan', () {
      String userId = "5678";
      fePersonalList.onPersonalPlanAccept(userId);
      fePersonalList.resetPersonalProgramFirstExperience(userId);
      PersonalProgramFirstExperience? persFE = fePersonalList
          .getFirstExpByUserId(userId) as PersonalProgramFirstExperience?;
      expect(persFE?.numPreviousFEsUsed, 3);
      expect(persFE?.dateTimePlanAccepted == null, true);
    });

    test('Personal hasFirstExperience available to use', () {
      String userId = "5678";
      fePersonalList.onPersonalPlanAccept(userId);
      Future.delayed(Duration(seconds: 1)).then((_) {
        expect(fePersonalList.hasFirstExperienceAvailableToUse(userId), false);
        fePersonalList.resetPersonalProgramFirstExperience(userId);
        expect(fePersonalList.hasFirstExperienceAvailableToUse(userId), true);
      });
    });
  });

  group("Program set up", () {
    late DateTime nowDateTime;
    late TimeOfDay nowTime;
    late Program program;
    late FirstExperienceList feList;
    setUp(() {
      nowDateTime = TimeStamp.now();
      nowDateTime = DateTime(nowDateTime.year, nowDateTime.month,
          nowDateTime.day, nowDateTime.minute);
      nowTime = TimeOfDay(hour: nowDateTime.hour, minute: nowDateTime.minute);
      program = Program.InitializeDraft(UserModel());
      program.startDate = nowDateTime.subtract(Duration(days: 2));
      program.frequency = Frequency.weekly;
      feList = FirstExperienceList(feListType: FirstExperienceListType.group);
    });

    test('Group start FE countdown 2 days before class', () {
      TimeOfDay occurrenceStartTime =
          TimeOfDay(hour: nowTime.hour + 2, minute: nowTime.minute);
      TimeOfDay occurrenceEndTime =
          TimeOfDay(hour: nowTime.hour + 4, minute: nowTime.minute);
      program.startDate = nowDateTime;
      program.frequency = Frequency.weekly;
      program.occurrences!.setOccurrenceTime(
          index: nowDateTime.weekday + 1,
          time: occurrenceStartTime,
          start: true);
      program.occurrences!.setOccurrenceTime(
          index: nowDateTime.weekday + 1,
          time: occurrenceEndTime,
          start: false);
      DateTime estimatedFEEndTime = nowDateTime.add(Duration(
          days: 2,
          hours: 4,
          minutes: AppConstants.firstExperienceLengthInMinutes));
      String userIdNotInList = "1234";
      DateTime nextOccEndTime = program.nextOccurrenceEndTime();
      feList.startFETimer(userIdNotInList, nextOccEndTime);
      expect(feList.getFEEndTime(userIdNotInList), estimatedFEEndTime);
    });

    test('Group start FE countdown after class ended, next class in 3 weeks',
        () {
      program.frequency = Frequency(frequencyType: FrequencyType.triweekly);
      TimeOfDay occurrenceStartTime =
          TimeOfDay(hour: nowTime.hour - 2, minute: nowTime.minute);
      TimeOfDay occurrenceEndTime =
          TimeOfDay(hour: nowTime.hour - 1, minute: nowTime.minute);
      program.occurrences!.setOccurrenceTime(
          index: nowDateTime.weekday - 1,
          time: occurrenceStartTime,
          start: true);
      program.occurrences!.setOccurrenceTime(
          index: nowDateTime.weekday - 1,
          time: occurrenceEndTime,
          start: false);
      DateTime estimatedFEEndTime = nowDateTime
          .add(Duration(days: 21))
          .subtract(Duration(hours: 1))
          .add(Duration(minutes: AppConstants.firstExperienceLengthInMinutes));
      String userIdNotInList = "1234";
      DateTime nextOccEndTime = program.nextOccurrenceEndTime();
      feList.startFETimer(userIdNotInList, nextOccEndTime);
      expect(feList.getFEEndTime(userIdNotInList), estimatedFEEndTime);
    });
  });
}
