import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/utils/chat_types.dart';
import '../extensions/date_time.dart';

enum ReportSourceType {
  sesh,
  program,
  villagePost,
  villagePostResponse,
  profile,
  video,
  study
}

class ChatMessage{
  ChatMessage({
    required this.author,
    required this.content,
    required this.datetime,
    this.starredMemberId,
    this.image,
    this.pdfDocument,
    this.audio,
    this.audioDuration,
    this.name,
    this.id,
    this.isSend = true,
    this.hasError = false,
    this.isInformationLine = false,
    this.isNotifierCard = false,
    this.ownerAccessOnly = false,
    this.isReport = false,
    this.reportSourceType,
    this.reportSourceId,
    this.isProgramPoll = false,
    this.programPollId,
    this.studyVideoUserId,
    this.isDeleted = false,
    this.updatedatetime,
    this.isEdited = false,
    this.replyChatId,
    this.taggedMembers,
  }) {
    starredMemberId = starredMemberId ?? [];
  }
  
  String? replyChatId;
  bool isDeleted;
  String? audio;
  int? audioDuration;
  String? image;
  String? pdfDocument;
  String? name;
  String author;
  String content;
  DateTime datetime;
  DateTime? updatedatetime;
  String? id;
  bool isSend;
  bool hasError;
  bool isInformationLine;
  bool isNotifierCard;
  bool ownerAccessOnly;
  bool isReport;
  ReportSourceType? reportSourceType;
  String? reportSourceId;
  bool isProgramPoll;
  String? programPollId;
  String? studyVideoUserId;
  bool isEdited;
  List<String>? starredMemberId;
  List<TaggedMember>? taggedMembers;

  factory ChatMessage.fromMap(Map<String, dynamic> json){
    List<TaggedMember> taggedMembers = ((json[AppConstants.taggedMembers] ?? []) as List<dynamic>)
        .map((e) => TaggedMember.fromMap(e))
        .toList(); 
    return ChatMessage(
        taggedMembers: taggedMembers,
        replyChatId: json[AppConstants.replyChatId] ?? "",
        isEdited : json[AppConstants.isEdited] ?? false,
        isDeleted : json[AppConstants.isDeleted] ?? false,
        author: json[AppConstants.author] ?? "",
        starredMemberId: (json[AppConstants.starredMemberId] ?? []).map<String>((e) => e.toString()).toList(),
        content: json[AppConstants.content] ?? "",
        updatedatetime: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.updateUtcDateTime]),
        datetime: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.utcDateTime]) ?? DateTime.now(),
        image: json[AppConstants.avatar] ?? "",
        pdfDocument: json[AppConstants.pdfDocument] ?? "",
        audio: json[AppConstants.audio] ?? "",
        audioDuration: json[AppConstants.audioDuration],
        name: json[AppConstants.name] ?? "",
        id: json[AppConstants.id],
        isSend: json[AppConstants.isUploaded] ?? true,
        hasError: json[AppConstants.hasError] ?? false,
        isInformationLine: json[AppConstants.isInformationLine] ?? false,
        ownerAccessOnly: json[AppConstants.ownerAccessOnly] ?? false,
        isReport: json[AppConstants.isReport] ?? false,
        reportSourceType: _reportSourceTypeFromString(json[AppConstants.reportSourceType]),
        reportSourceId: json[AppConstants.reportSourceId],
        isProgramPoll: json[AppConstants.isProgramPoll] ?? false,
        programPollId: json[AppConstants.programPollId]?.toString(),
        studyVideoUserId: json[AppConstants.studyVideoUserId]
    );
  }

  Map<String, dynamic> toMap(){
    return {
      AppConstants.taggedMembers : taggedMembers?.map((e) => e.toMap()).toList(),
      AppConstants.replyChatId : replyChatId ?? "",
      AppConstants.isDeleted : isDeleted,
      AppConstants.isEdited : isEdited,
      AppConstants.author: author,
      AppConstants.isUploaded: isSend,
      AppConstants.hasError: hasError,
      AppConstants.starredMemberId: starredMemberId,
      AppConstants.content: content,
      AppConstants.updateUtcDateTime : updatedatetime ?? TimeStamp.now(),
      AppConstants.utcDateTime: datetime,
      AppConstants.avatar: image ?? "",
      AppConstants.pdfDocument : pdfDocument ?? "",
      AppConstants.audio: audio ?? "",
      AppConstants.audioDuration: audioDuration,
      AppConstants.name: name ?? "",
      AppConstants.id: id,
      AppConstants.isInformationLine: isInformationLine,
      AppConstants.ownerAccessOnly: ownerAccessOnly,
      AppConstants.isReport: isReport,
      AppConstants.reportSourceType: reportSourceTypeToString(reportSourceType),
      AppConstants.reportSourceId: reportSourceId,
      AppConstants.isProgramPoll: isProgramPoll,
      AppConstants.programPollId: programPollId,
      AppConstants.studyVideoUserId: studyVideoUserId
    };
  }

  static String? reportSourceTypeToString(reportSourceType, {bool constant = true}) {
    switch (reportSourceType) {
      case ReportSourceType.sesh:
        return constant ? AppConstants.sesh : AppLanguage.sesh;
      case ReportSourceType.program:
        return constant ? AppConstants.program : AppLanguage.program;
      case ReportSourceType.villagePost:
        return constant ? AppConstants.villagePost : AppLanguage.villagePost;
      case ReportSourceType.villagePostResponse:
        return constant ? AppConstants.villagePostResponse : AppLanguage.villagePostResponse;
      case ReportSourceType.profile:
        return constant ? AppConstants.profile : AppLanguage.profile;
      case ReportSourceType.video:
        return constant ? AppConstants.video : AppLanguage.video;
      case ReportSourceType.study:
        return constant ? AppConstants.study : AppLanguage.study;
      default:
        return null;
    }
  }

  static ReportSourceType? _reportSourceTypeFromString(String? reportSourceTypeString) {
    switch (reportSourceTypeString) {
      case AppConstants.sesh:
        return ReportSourceType.sesh;
      case AppConstants.program:
        return ReportSourceType.program;
      case AppConstants.villagePost:
        return ReportSourceType.villagePost;
      case AppConstants.villagePostResponse:
        return ReportSourceType.villagePostResponse;
      case AppConstants.profile:
        return ReportSourceType.profile;
      case AppConstants.video:
        return ReportSourceType.video;
      case AppConstants.study:
        return ReportSourceType.study;
      default:
        return null;
    }
  }
}

class TaggedMember {
  String userId;
  String tag;

  TaggedMember({required this.userId,required this.tag});

  Map<String, dynamic> toMap() {
    return {
      AppConstants.tag :tag,
      AppConstants.userId: userId,
    };
  }

  factory TaggedMember.fromMap(Map<String, dynamic> json) {
    return TaggedMember(
      tag: json[AppConstants.tag] ?? '',
      userId : json[AppConstants.userId] ?? '',
    );
  }
}

class SavedScheduledMessages {
  String id;
  String author;
  String? chatId;
  DateTime? scheduledDate;
  ChatType? savedOrScheduledIn;
  bool isVnote;
  ChatMessage chatMessage;

  SavedScheduledMessages({
    required this.author,
    required this.chatMessage,
    this.savedOrScheduledIn,
    this.isVnote = false,
    this.id = '',
    this.chatId,
    this.scheduledDate,
  });

  factory SavedScheduledMessages.fromMap(Map<String, dynamic> json) => SavedScheduledMessages(
    id: json[AppConstants.id],
    chatId: json[AppConstants.chatId],
    author: json[AppConstants.author],
    isVnote: json[AppConstants.isVnote] ?? false,
    scheduledDate: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.utcDateTime]),
    savedOrScheduledIn: _chatTypeFromString(json[AppConstants.saveOrScheduleIn]),
    chatMessage: ChatMessage.fromMap(json[AppConstants.messages]));

  toMap() => {
    AppConstants.saveOrScheduleIn: _chatTypeToString(savedOrScheduledIn),
    AppConstants.author: author,
    AppConstants.chatId: chatId,
    AppConstants.isVnote: isVnote,
    AppConstants.utcDateTime: scheduledDate,
    AppConstants.messages: chatMessage.toMap()
  };

  static String? _chatTypeToString(saveOrScheduleIn) {
    switch (saveOrScheduleIn) {
      case ChatType.sesh:
        return AppConstants.sesh;
      case ChatType.program:
        return AppConstants.program;
      case ChatType.private:
        return AppConstants.pchat;
      default:
        return null;
    }
  }

  static ChatType? _chatTypeFromString(String? saveOrScheduledIn) {
    switch (saveOrScheduledIn) {
      case AppConstants.sesh:
        return ChatType.sesh;
      case AppConstants.program:
        return ChatType.program;
      case AppConstants.pchat:
        return ChatType.private;
      default:
        return null;
    }
  }
}