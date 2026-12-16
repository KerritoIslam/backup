import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mura/extensions/double.dart';
import 'package:mura/objects/occurrence.dart';

void main() {
  late OccurrenceList occList;

  setUp(() {
    occList = OccurrenceList();
  });

  group('Occurrence List hrs per day calculation', () {
    test('Test 1', () {
      occList.setOccurrenceTime(index: 0, time: TimeOfDay(hour: 15, minute: 0), start: true);
      occList.setOccurrenceTime(index: 0, time: TimeOfDay(hour: 17, minute: 0), start: false);
      occList.setOccurrenceTime(index: 2, time: TimeOfDay(hour: 16, minute: 0), start: true);
      occList.setOccurrenceTime(index: 2, time: TimeOfDay(hour: 20, minute: 0), start: false);
      occList.setOccurrenceTime(index: 4, time: TimeOfDay(hour: 12, minute: 0), start: true);
      occList.setOccurrenceTime(index: 4, time: TimeOfDay(hour: 17, minute: 0), start: false);
      expect(occList.getHrsPerDay.toXDecimalPlaces(numDecimals: 2), "3.67");
    });

    test('Test 2, missing a start time', () {
      occList.setOccurrenceTime(index: 0, time: TimeOfDay(hour: 15, minute: 0), start: true);
      occList.setOccurrenceTime(index: 0, time: TimeOfDay(hour: 17, minute: 0), start: false);
      occList.setOccurrenceTime(index: 2, time: TimeOfDay(hour: 20, minute: 0), start: false);
      occList.setOccurrenceTime(index: 4, time: TimeOfDay(hour: 12, minute: 0), start: true);
      occList.setOccurrenceTime(index: 4, time: TimeOfDay(hour: 17, minute: 0), start: false);
      expect(occList.getHrsPerDay.toXDecimalPlaces(numDecimals: 2), "3.5");
    });

    test('Test 3, missing an end time', () {
      occList.setOccurrenceTime(index: 0, time: TimeOfDay(hour: 15, minute: 0), start: true);
      occList.setOccurrenceTime(index: 0, time: TimeOfDay(hour: 17, minute: 0), start: false);
      occList.setOccurrenceTime(index: 2, time: TimeOfDay(hour: 16, minute: 0), start: true);
      occList.setOccurrenceTime(index: 2, time: TimeOfDay(hour: 20, minute: 0), start: false);
      occList.setOccurrenceTime(index: 4, time: TimeOfDay(hour: 12, minute: 0), start: true);
      expect(occList.getHrsPerDay.toXDecimalPlaces(numDecimals: 2), "3");
    });
  });
}
