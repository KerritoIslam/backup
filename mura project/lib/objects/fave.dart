import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/video_study.dart';
import 'sesh_program.dart';

class Fave {
  FaveType type;
  String id;
  DateTime faveDate;
  Sesh? sesh;
  Program? program;
  StudyPost? study;
  Video? video;
  String? videoStudyAuthor;

  Fave({
    required this.type,
    required this.id,
    required this.faveDate,
      required this.videoStudyAuthor
  });

  factory Fave.fromSnapshot(DocumentSnapshot snapshot){
    Map<String, dynamic> json = snapshot.data() as Map<String, dynamic>;
    json[AppConstants.id] = snapshot.id;
    return Fave.fromMap(json);
  }

  factory Fave.fromMap(Map<String, dynamic> json) => Fave(
      type: faveTypeFromString(json[AppConstants.type]),
      id: json[AppConstants.id],
      faveDate: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.faveDate]) ?? DateTime.now(),
      videoStudyAuthor: json[AppConstants.videoStudyAuthor]
    );

  Map<String, dynamic> toMap(){
    return {
      AppConstants.type: stringFromFaveType(type),
      AppConstants.id: id,
      AppConstants.faveDate: faveDate,
      AppConstants.videoStudyAuthor: videoStudyAuthor
    };
  }

  static separateVideoStudyByAuthor(List<Fave> videoStudys) {
    Map<String, List<String>> videoStudysAuthorsList = {};
    for (Fave studyFave in videoStudys) {
      if (videoStudysAuthorsList.keys.contains(studyFave.videoStudyAuthor)) {
        videoStudysAuthorsList[studyFave.videoStudyAuthor]!.add(studyFave.id);
      } else if (studyFave.videoStudyAuthor != null) {
        videoStudysAuthorsList[studyFave.videoStudyAuthor!] = [studyFave.id];
      }
    }
    return videoStudysAuthorsList;
  }

  static FaveType faveTypeFromString(String faveType) {
    switch (faveType) {
      case AppConstants.sesh:
        return FaveType.sesh;
      case AppConstants.program:
        return FaveType.program;
      case AppConstants.study:
        return FaveType.study;
      case AppConstants.video:
        return FaveType.video;
    }
    if (faveType == "blog") return FaveType.program; // temperary to be removed 
    throw Exception("Invalid fave type");
  }

  static String stringFromFaveType(FaveType faveType) {
    switch (faveType) {
      case FaveType.sesh:
        return AppConstants.sesh;
      case FaveType.program:
        return AppConstants.program;
      case FaveType.study:
        return AppConstants.study;
      case FaveType.video:
        return AppConstants.video;
    }
  }
}

enum FaveType {
  sesh,
  program,
  study,
  video
}