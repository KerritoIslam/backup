import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/track_data.dart';

enum BcastType { post, sesh, program, track, video, study }

class VillagePost {
  VillagePost(
      {required this.author,
      required this.content,
      required this.datetime,
      required this.likes,
      required this.shares,
      required this.media,
      required this.reports,
      this.responseEnabled = true,
      this.bCastEnabled = true,
      this.id,
      this.originalPost,
      this.shareId,
      this.bcastType,
      this.seshId,
      this.programId,
      this.trackData,
      this.videoId,
      this.studyId,
      this.isUploaded = true,
      this.hasError = false,
      this.studyVideoAuthorId});

  String author;
  String content;
  DateTime datetime;
  List<String> likes;
  List<String> reports;
  List<Map<String, dynamic>> shares;
  List<Map<String, dynamic>> media;
  String? id;
  bool responseEnabled;
  bool bCastEnabled;
  bool isStarred = false;
  String? originalPost;
  bool isUploaded;
  bool hasError;
  String? shareId;
  BcastType? bcastType;
  String? seshId;
  String? programId;
  TrackData? trackData;
  String? videoId;
  String? studyId;
  String? studyVideoAuthorId;

  factory VillagePost.fromMap(Map<String, dynamic> json) {
    List likeList = json[AppConstants.likes] ?? [];
    List shareList = json[AppConstants.shares] ?? [];
    List mediaList = json[AppConstants.media] ?? [];
    List reportList = json[AppConstants.reports] ?? [];
    Map<String, dynamic>? trackDataMap = json[AppConstants.trackData];
    TrackData? trackDataFinal;
    if (trackDataMap != null) {
      trackDataFinal = TrackData.fromMap(trackDataMap);
    }

    return VillagePost(
      author: json[AppConstants.author],
      content: json[AppConstants.content],
      responseEnabled: json[AppConstants.responseEnabled],
      datetime: json[AppConstants.utcDateTime].toDate(),
      likes: likeList.map((e) => e as String).toList(),
      shares: shareList.map((e) => e as Map<String, dynamic>).toList(),
      media: mediaList.map((e) => e as Map<String, dynamic>).toList(),
      id: json[AppConstants.id],
      hasError: json[AppConstants.hasError] ?? false,
      isUploaded: json[AppConstants.isUploaded] ?? true,
      bCastEnabled: json[AppConstants.bCastEnabled] ?? true,
      reports: reportList.map((e) => e as String).toList(),
      originalPost: json[AppConstants.originalPost],
      shareId: json[AppConstants.shareId],
      bcastType: _stringToBcastType(json[AppConstants.bcastType]),
      seshId: json[AppConstants.seshId],
      programId: json[AppConstants.programId],
      trackData: trackDataFinal,
      videoId: json[AppConstants.videoId],
      studyId: json[AppConstants.studyId],
      studyVideoAuthorId: json[AppConstants.studyVideoAuthorId],
    );
  }

  Map<String, dynamic> toMap({isNew = true}) {
    return {
      AppConstants.id: id,
      AppConstants.author: author,
      AppConstants.content: content,
      AppConstants.utcDateTime: TimeStamp.now(),
      AppConstants.likes: likes,
      AppConstants.shares: shares,
      AppConstants.media: media,
      AppConstants.isUploaded: isUploaded,
      AppConstants.hasError: hasError,
      AppConstants.responseEnabled: responseEnabled,
      AppConstants.bCastEnabled: bCastEnabled,
      AppConstants.originalPost: originalPost,
      AppConstants.shareId: shareId,
      AppConstants.bcastType: _bcastTypeToString(bcastType),
      AppConstants.seshId: seshId,
      AppConstants.programId: programId,
      AppConstants.trackData: trackData?.toMap(),
      AppConstants.videoId: videoId,
      AppConstants.studyId: studyId,
      AppConstants.studyVideoAuthorId: studyVideoAuthorId,
    };
  }

  static String? _bcastTypeToString(BcastType? value) {
    switch (value) {
      case BcastType.post:
        return AppConstants.post;
      case BcastType.sesh:
        return AppConstants.sesh;
      case BcastType.program:
        return AppConstants.program;
      case BcastType.track:
        return AppConstants.track;
      case BcastType.study:
        return AppConstants.study;
      case BcastType.video:
        return AppConstants.video;
      default:
        return null;
    }
  }

  static BcastType? _stringToBcastType(String? value) {
    switch (value) {
      case AppConstants.post:
        return BcastType.post;
      case AppConstants.sesh:
        return BcastType.sesh;
      case AppConstants.program:
        return BcastType.program;
      case AppConstants.track:
        return BcastType.track;
      case AppConstants.study:
        return BcastType.study;
      case AppConstants.video:
        return BcastType.video;
    }
    return null;
  }
}

class VillageFeed {
  final String id;
  final String? author;
  final bool isStarred;
  final DateTime? datetime;

  VillageFeed(
      {required this.id,
      required this.author,
      required this.isStarred,
      required this.datetime});

  factory VillageFeed.fromMap(Map<String, dynamic> json) => VillageFeed(
      id: json[AppConstants.id] ?? "",
      author: json[AppConstants.author],
      isStarred: json[AppConstants.isStarred] ?? false,
      datetime: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.utcDateTime]));
}

class VillageReply {
  VillageReply(
      {required this.author,
      required this.content,
      required this.datetime,
      this.isQuestion = false,
      this.updatedatetime,
      this.target = "",
      this.id,
      this.likes,
      this.reports,
      this.replies,
      this.numReplies = 0}) {
    likes = likes ?? [];
    reports = reports ?? [];
    replies = replies ?? [];
    isQuestion = content.contains("?");
  }

  String author;
  String target;
  String content;
  bool isQuestion;
  DateTime datetime;
  DateTime? updatedatetime;
  String? id;
  List<String>? likes;
  List<String>? reports;
  List<VillageReply>? replies;
  int numReplies;

  factory VillageReply.fromMap(Map<String, dynamic> json) {
    List likeList = json[AppConstants.likes] ?? [];
    var updateDateTimeObject = json[AppConstants.updateUtcDateTime];
    List reportList = json[AppConstants.reports] ?? [];
    String content = json[AppConstants.content] ?? "";

    return VillageReply(
        updatedatetime: updateDateTimeObject.runtimeType == DateTime
            ? updateDateTimeObject
            : updateDateTimeObject?.toDate() ??
                json[AppConstants.utcDateTime].toDate(),
        author: json[AppConstants.author],
        content: content,
        isQuestion: json[AppConstants.isQuestion] ?? content.contains("?"),
        datetime: json[AppConstants.utcDateTime].toDate(),
        target: json[AppConstants.target] ?? "",
        id: json[AppConstants.id],
        likes: likeList.map((e) => e as String).toList(),
        reports: reportList.map((e) => e as String).toList(),
        numReplies: json[AppConstants.numReplies] ?? 0);
  }

  Map<String, dynamic> toMap({isNew = true}) {
    return {
      AppConstants.updateUtcDateTime: updatedatetime,
      AppConstants.author: author,
      AppConstants.target: target,
      AppConstants.content: content,
      AppConstants.isQuestion: isQuestion,
      AppConstants.utcDateTime: datetime,
      AppConstants.id: id,
      AppConstants.likes: likes,
      AppConstants.numReplies: numReplies,
      AppConstants.reports: reports
    };
  }
}
