import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';

class DatabaseCleaningMethods {
  static Map<String, dynamic> purifyDatabaseSnapshot(DocumentSnapshot snapshot, {bool assignId = false}) {
    var rawData = snapshot.data();
    Map<String, dynamic> rawMap = {};
    if (rawData != null) rawMap = rawData as Map<String, dynamic>;
    if (assignId) rawMap[AppConstants.id] = snapshot.id;
    return rawMap;
  }

  static Map<String, Map<String, dynamic>> purifyDatabaseQuerySnapshot(QuerySnapshot snapshot) {
    var rawDocs = snapshot.docs;
    Map<String, Map<String, dynamic>> rawMap = {};
    if (rawDocs.isNotEmpty) {
      for (var e in rawDocs) {
        if (e.data() != null) {
          rawMap[e.id] = e.data() as Map<String, dynamic>;
        }
      }
    }
    return rawMap;
  }

  static DateTime? getDateTimeForFromMap(dynamic value) {
    if (value != null) {
      if (value is DateTime) {
        return value;
      } else {
        return (value as Timestamp?)!.toDate();
      }
    } else {
      return null;
    }
  }

  static TimeOfDay? getTimeOfDayFromMap(dynamic value) {
    DateTime? dateValue = getDateTimeForFromMap(value);
    if (dateValue != null) {
      return TimeOfDay(hour: dateValue.hour, minute: dateValue.minute);
    } else {
      return null;
    }
  }

  static DateTime? formatTimeOfDayForUpload(TimeOfDay? tod) {
    if (tod != null) {
      return DateTime(
          DateTime.now().year, DateTime.now().month, DateTime.now().day, tod.hour, tod.minute);
    } else {
      return null;
    }
  }
}
