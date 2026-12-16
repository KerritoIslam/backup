import 'package:flutter/material.dart';

extension TimeOfDayExtension on TimeOfDay {
  String get toFormattedString =>
    "$hourOfPeriod:${minute.toString().padLeft(2, '0')}${period.name}";

  double get lengthInHours => hour + minute/60;

  bool isBefore(TimeOfDay other) {
    if (hour < other.hour) {
      return true;
    } else if (hour == other.hour && minute < other.minute) {
      return true;
    } else {
      return false;
    }
  }
}
