import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';

class BnaImages{
  BnaImages({
    this.beforeImage,
    this.afterImage,
    this.beforeDate,
    this.afterDate,
    this.beforeTime,
    this.afterTime
  });

  String? beforeImage;
  String? afterImage;
  DateTime? beforeDate;
  DateTime? afterDate;
  TimeOfDay? beforeTime;
  TimeOfDay? afterTime;

  factory BnaImages.fromMap(Map<String, dynamic> json){
    final beforeDateJson = json[AppConstants.startDate];
    final beforeTimeJson = json[AppConstants.startTime];
    final beforeTimeDate= (beforeTimeJson.runtimeType == Timestamp) ? DatabaseCleaningMethods.getDateTimeForFromMap(beforeTimeJson) : beforeTimeJson;
    final afterDateJson = json[AppConstants.endDate];
    final afterTimeJson = json[AppConstants.endTime];
    final afterTimeDate= (afterTimeJson.runtimeType == Timestamp) ? DatabaseCleaningMethods.getDateTimeForFromMap(afterTimeJson) : afterTimeJson;
    return BnaImages(
      beforeImage: json[AppConstants.before],
      afterImage: json[AppConstants.after],
      beforeDate: beforeDateJson != null ? (beforeDateJson as Timestamp?)!.toDate() : null,
      afterDate: afterDateJson != null ? (afterDateJson as Timestamp?)!.toDate() : null,
      beforeTime: beforeTimeDate != null ? TimeOfDay(hour: beforeTimeDate.hour, minute: beforeTimeDate.minute) : null,
      afterTime: afterTimeDate != null ? TimeOfDay(hour: afterTimeDate.hour, minute: afterTimeDate.minute) : null,
    );
  }

  Map<String, dynamic> toMap(){
    return {
      AppConstants.before: beforeImage,
      AppConstants.after: afterImage,
      AppConstants.startDate: beforeDate,
      AppConstants.endDate: afterDate,
      AppConstants.startTime: beforeTime != null 
        ? DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, beforeTime!.hour, beforeTime!.minute)
        : null,
      AppConstants.endTime: afterTime != null 
        ? DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, afterTime!.hour, afterTime!.minute)
        : null,
    };
  }

}