import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/notification/actions/action_controller.dart';
import 'package:mura/objects/notification/enums/notification_action.dart';
import 'package:mura/objects/notification/enums/notification_type.dart';



class MuraNotification {
  MuraNotification({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.body,
    this.title,
    this.image,
    this.boldedPhrases,
    this.alreadyRead = false,
    this.isRequest = false,
    this.isResolved = false,
    this.acceptAction,
    this.declineAction,
    this.confirmAction,
    this.onClickAction,
    this.onImageClickAction,
    this.actionArguments,
    this.acceptDeclineStatus,
  });

  String id;
  DateTime timestamp;
  NotificationType type;
  String? body;
  String? title;
  String? image;
  List<String>? boldedPhrases;
  bool alreadyRead;
  bool isRequest;
  bool isResolved; // Once action is taken (confirm/decline/accept), this will be true
  NotificationAction? acceptAction;
  NotificationAction? declineAction;
  NotificationAction? confirmAction;
  NotificationAction? onClickAction;
  NotificationAction? onImageClickAction;
  Map<String, dynamic>? actionArguments;
  NotificationAcceptDeclineStatus? acceptDeclineStatus;

  factory MuraNotification.fromMap(Map<String, dynamic> json) {
    var timestampJson = json[AppConstants.timestamp];
    List boldedPhrasesList = json[AppConstants.boldedPhrases] ?? [];
    return MuraNotification(
      id: json[AppConstants.id],
      timestamp: timestampJson is Timestamp ? (timestampJson).toDate() : timestampJson,
      type: NotificationTypeExtension.getNotificationTypeByName(json[AppConstants.type]) ??
          NotificationType.simple,
      body: json[AppConstants.body],
      title: json[AppConstants.title],
      image: json[AppConstants.image],
      boldedPhrases: boldedPhrasesList.map((phrase) => phrase.toString()).toList(),
      alreadyRead: json[AppConstants.alreadyRead] ?? false,
      isRequest: json[AppConstants.isRequest] ?? false,
      isResolved: json[AppConstants.isResolved] ?? false,
      acceptAction:
          NotificationActionExtension.getNotificationActionByName(json[AppConstants.acceptAction]),
      declineAction:
          NotificationActionExtension.getNotificationActionByName(json[AppConstants.declineAction]),
      confirmAction:
          NotificationActionExtension.getNotificationActionByName(json[AppConstants.confirmAction]),
      onClickAction:
          NotificationActionExtension.getNotificationActionByName(json[AppConstants.onClickAction]),
      onImageClickAction: NotificationActionExtension.getNotificationActionByName(
          json[AppConstants.onImageClickAction]),
      actionArguments: json[AppConstants.actionArguments],
      acceptDeclineStatus: NotificationAcceptDeclineStatusExtension.getNotificationAcceptDeclineStatusByName(json[AppConstants.acceptDeclineStatus]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.id: id,
      AppConstants.timestamp: timestamp,
      AppConstants.type: type.name,
      AppConstants.body: body,
      AppConstants.title: title,
      AppConstants.image: image,
      AppConstants.boldedPhrases: boldedPhrases,
      AppConstants.alreadyRead: alreadyRead,
      AppConstants.isRequest: isRequest,
      AppConstants.isResolved: isResolved,
      AppConstants.acceptAction: acceptAction?.name,
      AppConstants.declineAction: declineAction?.name,
      AppConstants.confirmAction: confirmAction?.name,
      AppConstants.onClickAction: onClickAction?.name,
      AppConstants.onImageClickAction: onImageClickAction?.name,
      AppConstants.actionArguments: actionArguments,
      AppConstants.acceptDeclineStatus: acceptDeclineStatus?.name,
    };
  }

  void runNotificationAction(context, NotificationAction? action) => actionController(context, action, actionArguments, this);
}
