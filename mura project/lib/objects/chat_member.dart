import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/chat_message.dart';

class ChatMemberInfo {
  ChatMemberInfo({
    required this.userId,
    required this.isAdmin,
     required this.chatId,
    this.dateJoinedChat,
    this.basedInPosition,
    this.isSpecialGuest = false,
    //UserInfo properties (not saved on ChatMember object)
    this.firstName = "",
    this.lastName = "",
    this.avatar = "",
    this.title = "",
    required this.status,
    required this.userType,
    this.presence = false,
    this.starredMessages,
    required this.isActive,
    this.lastOpened,
    required this.sex,
  });

  String userId;
  String firstName;
  String lastName;
  Position? basedInPosition;
  List<dynamic>? starredMessages;
  String avatar;
  String title;
  String status;
  String userType;
  bool presence;
  bool isAdmin;
  String chatId;
  DateTime? dateJoinedChat;
  bool isSpecialGuest;
  //UserInfo properties (not saved on ChatMember object)
  String sex;
  bool isActive;
  DateTime? lastOpened;

  factory ChatMemberInfo.fromMap(Map<String, dynamic> json) {
    final loc = json[AppConstants.basedInPosition] ?? {};
    final GeoPoint? point = loc['geopoint'];
    return ChatMemberInfo(
      userId: json[AppConstants.id] ?? "",
      sex: json[AppConstants.gender] ?? "",
      isAdmin: json[AppConstants.isAdmin] ?? false,
      userType: json[AppConstants.userType] ?? "",
      basedInPosition: point != null
          ? Position(
              longitude: point.longitude,
              latitude: point.latitude,
              accuracy: 0,
              altitude: 0,
              heading: 0,
              speed: 0,
              speedAccuracy: 0,
              timestamp: DateTime.now(),
              altitudeAccuracy: 0,
              headingAccuracy: 0)
          : null,
      starredMessages: json[AppConstants.starredMessages] ?? [],
      firstName: json[AppConstants.firstName] ?? "",
      lastName: json[AppConstants.lastName] ?? "",
      avatar: json[AppConstants.avatar] ?? "",
      status: json[AppConstants.status] ?? '',
      chatId: json[AppConstants.chatId] ?? "",
      isActive: json[AppConstants.isActive] ?? false,
      lastOpened: json[AppConstants.lastOpened]?.toDate(),
      isSpecialGuest: json[AppConstants.isSpecialGuest] ?? false,
      dateJoinedChat:
          json[AppConstants.dateJoinedChat]?.toDate() ?? DateTime.now(),
    );
  }

  toMap() => {
        AppConstants.chatId: chatId,
        AppConstants.isActive: isActive,
        AppConstants.isAdmin: isAdmin,
        AppConstants.userType: userType,
        AppConstants.starredMessages: starredMessages ?? [],
        AppConstants.lastOpened: lastOpened,
        AppConstants.isSpecialGuest: isSpecialGuest,
        AppConstants.dateJoinedChat: dateJoinedChat,
        AppConstants.status: status,
        AppConstants.gender: sex,
      };
  String generateFullName(
      {bool andTitle = false, bool abbreviatedTitle = false}) {
    String result = "$firstName $lastName";
    if (andTitle && title.isNotEmpty) {
      if (abbreviatedTitle) {
        result =
            "${AppMethods.abbreviatedTitleStringFromConstant(title)} $result";
      } else {
        result = "${AppMethods.titleStringFromConstant(title)} $result";
      }
    }
    return result;
  }
}

class ParticipantInfo {
  ParticipantInfo({
    required this.userId,
    required this.chatId,
    this.dateJoinedChat,
    required this.isActive,
    this.lastOpened,
    this.dateleaveChat,
    this.hasUnreadMesssages = false,
    this.isExpelled,
    this.isStarred = false,
    this.lastMessage,
  });

  String userId;
  String chatId;
  DateTime? dateJoinedChat;
  DateTime? dateleaveChat;
  bool? isExpelled;
  bool isActive;
  DateTime? lastOpened;
  ChatMessage? lastMessage;
  bool hasUnreadMesssages;
  bool isStarred;

  factory ParticipantInfo.fromMap(Map<String, dynamic> json) {
    final lastMessageInfo =
        (json[AppConstants.lastMessage] as Map<String, dynamic>?) ?? {};
    return ParticipantInfo(
      userId: json[AppConstants.userId] ?? "",
      chatId: json[AppConstants.id] ?? "",
      isActive: json[AppConstants.isActive] ?? false,
      lastOpened: json[AppConstants.lastOpened]?.toDate(),
      dateJoinedChat: json[AppConstants.dateJoinedChat]?.toDate(),
      dateleaveChat: json[AppConstants.dateleaveChat]?.toDate(),
      hasUnreadMesssages: json[AppConstants.hasUnreadMessages] ?? false,
      isExpelled: json[AppConstants.isExpelled],
      isStarred: json[AppConstants.isStarred] ?? false,
      lastMessage: lastMessageInfo.isNotEmpty
          ? ChatMessage.fromMap(lastMessageInfo)
          : null,
    );
  }

  toMap() => {
        AppConstants.userId: userId,
        AppConstants.dateJoinedChat: dateJoinedChat,
        AppConstants.dateleaveChat: dateleaveChat,
        AppConstants.isExpelled: isExpelled,
        AppConstants.lastMessage: lastMessage?.toMap(),
        AppConstants.hasUnreadMessages: hasUnreadMesssages,
        AppConstants.isStarred: isStarred,
        AppConstants.lastOpened: lastOpened,
        AppConstants.isActive: isActive
      };
}
