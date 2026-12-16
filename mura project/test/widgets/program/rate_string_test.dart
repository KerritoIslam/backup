import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/frequency.dart';
import 'package:mura/objects/occurrence.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/program/widgets/main_view_content/functions/program_rate.dart';

void main() {
  late Program program;

  setUp(() {
    UserModel userModel = UserModel();
    userModel.userId = "TEST";
    program = Program.InitializeDraft(userModel);
  });

  group('Group program rate string calculation', () {
    test('PTest 1', () {
      program.isGroup = true;
      program.finalRate = 55;
      Builder(builder: (BuildContext context) {
        expect(getRateString(context, program), "\$55");
        return Placeholder();
      });
    });

    test('Test 2', () {
      program.isGroup = true;
      program.finalRate = 12233.23;
      Builder(builder: (BuildContext context) {
        expect(getRateString(context, program), "\$12233");
        return Placeholder();
      });
    });

    test('Test 3', () {
      program.isGroup = true;
      program.finalRate = null;
      Builder(builder: (BuildContext context) {
        expect(getRateString(context, program), "");
        return Placeholder();
      });
    });
  });

  group('Personal program rate string calculation', () {
    test('Test 1', () {
      program.isGroup = false;
      program.originalRate = 55;
      program.availableDays = [0, 2, 4, 6];
      program.availableFrequencies = [
        Frequency(frequencyType: FrequencyType.weekly),
        Frequency(frequencyType: FrequencyType.triweekly),
        Frequency(frequencyType: FrequencyType.biMonthly),
      ];
      Builder(builder: (BuildContext context) {
        expect(getRateString(context, program), "\$27.5 - \$2860");
        return Placeholder();
      });
    });

    test('Test 2', () {
      program.isGroup = false;
      program.originalRate = 10;
      program.availableDays = [0];
      program.availableFrequencies = [
        Frequency(frequencyType: FrequencyType.biweekly),
        Frequency(frequencyType: FrequencyType.triweekly),
      ];
      Builder(builder: (BuildContext context) {
        expect(getRateString(context, program), "\$15 - \$65");
        return Placeholder();
      });
    });

    test('Test 3', () {
      program.isGroup = false;
      program.originalRate = null;
      program.availableDays = [];
      program.availableFrequencies = [];
      Builder(builder: (BuildContext context) {
        expect(getRateString(context, program), "");
        return Placeholder();
      });
    });

    test('Test 4', () {
      program.isGroup = false;
      program.finalRate = 55;
      program.occurrences = OccurrenceList();
      program.occurrences!
          .setOccurrenceTime(index: 0, time: TimeOfDay(hour: 5, minute: 0), start: true);
      program.occurrences!
          .setOccurrenceTime(index: 0, time: TimeOfDay(hour: 6, minute: 30), start: false);
      program.occurrences!
          .setOccurrenceTime(index: 1, time: TimeOfDay(hour: 5, minute: 0), start: true);
      program.occurrences!
          .setOccurrenceTime(index: 1, time: TimeOfDay(hour: 6, minute: 30), start: false);
      program.occurrences!
          .setOccurrenceTime(index: 2, time: TimeOfDay(hour: 5, minute: 0), start: true);
      program.occurrences!
          .setOccurrenceTime(index: 2, time: TimeOfDay(hour: 6, minute: 30), start: false);
      program.occurrences!
          .setOccurrenceTime(index: 4, time: TimeOfDay(hour: 5, minute: 0), start: true);
      program.occurrences!
          .setOccurrenceTime(index: 4, time: TimeOfDay(hour: 6, minute: 30), start: false);
      program.occurrences!
          .setOccurrenceTime(index: 6, time: TimeOfDay(hour: 5, minute: 0), start: true);
      program.occurrences!
          .setOccurrenceTime(index: 6, time: TimeOfDay(hour: 6, minute: 30), start: false);
      program.frequency = Frequency(frequencyType: FrequencyType.triweekly);
      program.personalProgramStage = PersonalProgramStage.planSentToClient;
      Builder(builder: (BuildContext context) {
        expect(getRateString(context, program), "\$618.8");
        return Placeholder();
      });
    });
  });
}
