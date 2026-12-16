import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/first_experience.dart';

void main() {

  late PersonalProgramFirstExperience persProgFE;

  setUp(() {
    persProgFE = PersonalProgramFirstExperience(
      userId: "1234",
    );
  });

  test('Newly initialized object', () {
      expect("1234", persProgFE.userId);
      expect(null, persProgFE.dateTimePlanAccepted);
      expect(false, persProgFE.isAlreadyCompleted);
      expect(0, persProgFE.numPreviousFEsUsed);
  });
  

  test('OnPlanAccepted test', () {
    persProgFE.onPlanAccepted();
    DateTime now = TimeStamp.now().add(Duration(minutes: 1));
    expect(persProgFE.dateTimePlanAccepted?.isBefore(now), true);
  });

  test('resetUponReenter test', () {
    persProgFE.dateTimePlanAccepted = DateTime(2023, 2, 2, 2, 2, 2);
    persProgFE.numPreviousFEsUsed = 0;
    persProgFE.resetUponReenter();
    expect(persProgFE.numPreviousFEsUsed, 1);
    expect(persProgFE.dateTimePlanAccepted, null);
  });

  test('fromMap test with timestamp', () {
    Timestamp testTimestamp = Timestamp.fromMillisecondsSinceEpoch(1621339200000);
    DateTime expectedDate = DateTime(2021, 5, 18, 7);
    Map<String, dynamic> json = {
      AppConstants.userId: "1234",
      AppConstants.dateTimePlanAccepted: testTimestamp,
      AppConstants.numPreviousFEsUsed: 2
    };
    PersonalProgramFirstExperience ppFe = PersonalProgramFirstExperience.fromMap(json);
    expect(ppFe.userId, "1234");
    expect(ppFe.dateTimePlanAccepted, expectedDate);
    expect(ppFe.numPreviousFEsUsed, 2);
  });

  test('fromMap test with datetime', () {
    DateTime expectedDate = DateTime(2021, 5, 18, 7);
    Map<String, dynamic> json = {
      AppConstants.userId: "1234",
      AppConstants.dateTimePlanAccepted: expectedDate,
      AppConstants.numPreviousFEsUsed: 2
    };
    PersonalProgramFirstExperience ppFe = PersonalProgramFirstExperience.fromMap(json);
    expect(ppFe.userId, "1234");
    expect(ppFe.dateTimePlanAccepted, expectedDate);
    expect(ppFe.numPreviousFEsUsed, 2);
  });

  test('isAlreadyCompleted test', () {
    persProgFE.dateTimePlanAccepted = TimeStamp.now().subtract(Duration(minutes: 1));
    expect(persProgFE.isAlreadyCompleted, true);
  });
}