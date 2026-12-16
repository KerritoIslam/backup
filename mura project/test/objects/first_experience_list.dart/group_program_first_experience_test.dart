import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/first_experience.dart';

void main() {

  late GroupProgramFirstExperience grpProgFE;

  setUp(() {
    grpProgFE = GroupProgramFirstExperience(
      userId: "1234",
      endDateTime: DateTime(2023, 6, 1, 1, 1, 1)
    );
  });

  test('Newly initialized object', () {
      expect("1234", grpProgFE.userId);
      expect(DateTime(2023, 6, 1, 1, 1, 1), grpProgFE.endDateTime);
      expect(false, grpProgFE.isAlreadyCompleted);
      expect(false, grpProgFE.skipped);
  });
  
  test('isAlreadyCompleted test', () {
    grpProgFE.endDateTime = TimeStamp.now().subtract(Duration(minutes: 1));
    expect(grpProgFE.isAlreadyCompleted, true);
  });

  test('fromMap test with timestamp', () {
    Timestamp testTimestamp = Timestamp.fromMillisecondsSinceEpoch(1621339200000);
    DateTime expectedDate = DateTime(2021, 5, 18, 7);
    Map<String, dynamic> json = {
      AppConstants.userId: "1234",
      AppConstants.endDateTime: testTimestamp,
      AppConstants.skipped: false
    };
    GroupProgramFirstExperience gpFe = GroupProgramFirstExperience.fromMap(json);
    expect(gpFe.userId, "1234");
    expect(gpFe.endDateTime, expectedDate);
    expect(gpFe.skipped, false);
  });

  test('fromMap test with datetime', () {
    DateTime expectedDate = DateTime(2021, 5, 18, 7);
    Map<String, dynamic> json = {
      AppConstants.userId: "1234",
      AppConstants.endDateTime: expectedDate,
      AppConstants.skipped: false
    };
    GroupProgramFirstExperience gpFe = GroupProgramFirstExperience.fromMap(json);
    expect(gpFe.userId, "1234");
    expect(gpFe.endDateTime, expectedDate);
    expect(gpFe.skipped, false);
  });
}