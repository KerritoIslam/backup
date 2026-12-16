import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/video_study.dart';
import 'sesh_program.dart';

class Report {
  ReportType type;
  String id;
  DateTime reportDate;
  Sesh? sesh;
  Program? program;
  StudyPost? study;
  Video? video;
  String? videoStudyAuthor;

  Report({required this.type, required this.id, required this.reportDate, this.videoStudyAuthor});

  factory Report.fromMap(Map<String, dynamic> json) {
    return Report(
        type: reportTypeFromString(json[AppConstants.type]),
        id: json[AppConstants.id],
        reportDate: (json[AppConstants.reportDate] as Timestamp).toDate(),
        videoStudyAuthor: json[AppConstants.videoStudyAuthor]);
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.type: stringFromReportType(type),
      AppConstants.id: id,
      AppConstants.reportDate: reportDate,
      AppConstants.videoStudyAuthor: videoStudyAuthor
    };
  }

  static separateVideoStudyByAuthor(List<Report> videoStudys) {
    Map<String, List<String>> videoStudysAuthorsList = {};
    for (Report studyReport in videoStudys) {
      if (videoStudysAuthorsList.keys.contains(studyReport.videoStudyAuthor)) {
        videoStudysAuthorsList[studyReport.videoStudyAuthor]!.add(studyReport.id);
      } else if (studyReport.videoStudyAuthor != null) {
        videoStudysAuthorsList[studyReport.videoStudyAuthor!] = [studyReport.id];
      }
    }
    return videoStudysAuthorsList;
  }

  static ReportType reportTypeFromString(String reportType) {
    switch (reportType) {
      case AppConstants.sesh:
        return ReportType.sesh;
      case AppConstants.program:
        return ReportType.program;
      case AppConstants.study:
        return ReportType.study;
      case AppConstants.video:
        return ReportType.video;
    }
    throw Exception;
  }

  static String stringFromReportType(ReportType reportType) {
    switch (reportType) {
      case ReportType.sesh:
        return AppConstants.sesh;
      case ReportType.program:
        return AppConstants.program;
      case ReportType.study:
        return AppConstants.study;
      case ReportType.video:
        return AppConstants.video;
    }
  }
}

enum ReportType { sesh, program, study, video }
