import 'dart:async';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/firebase_options.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/call_log.dart';
import 'package:mura/models/call_model.dart';
import 'package:mura/objects/notification/actions/action_methods/program/open_vaudeo_log.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mura/utils/awesome_notification_controller.dart';

StreamSubscription<DocumentSnapshot>? subscription;

class CloudMessaging {
  late FirebaseMessaging messaging;
  final GlobalKey<NavigatorState> navigatorKey;
  final String userId;
  final String userPin;

  CloudMessaging(this.navigatorKey, this.userId, this.userPin) {
    messaging = FirebaseMessaging.instance;
  }
  Future<String?> getFCMToken() async {
    final fcmToken = await messaging.getToken();
    return fcmToken;
  }

  void tokenListener() {
    messaging.onTokenRefresh.listen((fcmToken) {
      debugPrint("FCM Token dinlemede");
    }).onError((err) {
      debugPrint("Token Listener error: $err");
    });
  }

  Future<void> getIOSPermission() async {
    if (Platform.isIOS) {
      await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
    }
  }

  void foreGroundMessageListener() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;
      if (notification != null && android != null && !kIsWeb) {
        debugPrint('Foreground notification');
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('A new onMessageOpenedApp event was published!');
    });
  }

  void initFcm() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('A new onMessageOpenedApp event was published!');
      _handelMessage(message);
    });
    FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {
      debugPrint('A new getInitialMessage event was published!');
      _handelMessage(message);
    });
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('A new onMessage event was published!');
      debugPrint(message.notification?.body);
    });
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  Future<void> initAwesomeNotification() async {
    await AwesomeNotifications().initialize(
        null,
        [
          NotificationChannel(
              criticalAlerts: true,
              locked: true,     
              importance: NotificationImportance.Max,
              channelGroupKey: 'basic_channel_group',
              channelKey: 'basic_channel',
              channelName: 'Basic notifications',
              channelDescription: 'Notification channel for basic tests')
        ],
        // Channel groups are only visual and are not required
        channelGroups: [
          NotificationChannelGroup(
              channelGroupKey: 'basic_channel_group',
              channelGroupName: 'Basic group')
        ],
        debug: true);
    await AwesomeNotifications().isNotificationAllowed().then((isAllowed) async {
      if (!isAllowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });
    await AwesomeNotifications().setListeners(
        onDismissActionReceivedMethod: AwesomeNotificationsController.onDismissActionReceived,
        onActionReceivedMethod: AwesomeNotificationsController.onActionReceived);
  } 

  Future<void> _waitUntilLogin() async {
    while (navigatorKey.currentContext == null) {
      await Future.delayed(AppConstants.waitUntilLogin);
    }
  }

  Future<void> _handelMessage(RemoteMessage? message) async {
    if (message == null) return;
    debugPrint(message.notification?.body);
    if (message.data.isEmpty) return;
    if (userId.isBlank) return;
    if (message.data[AppConstants.notificationType] != null &&
        message.data[AppConstants.notificationType] == AppConstants.call) {
      return;
    }
    await _waitUntilLogin();
    if (message.data[AppConstants.onClickAction] == AppConstants.pChatField) {
      Navigation.goToPchat(navigatorKey.currentContext!, userId: userId);
      await Future.delayed(Duration(seconds: 1), () => InfoSeriesPopup.showPinLoginPopUp(
        navigatorKey.currentContext!, userId, userPin));
      return;
    } else if (message.data[AppConstants.onClickAction] == AppConstants.upcoming) {
      Navigation.openProfile(navigatorKey.currentContext!, userId: userId, initialIndex: 1);
      await Future.delayed(Duration(seconds: 1), () => InfoSeriesPopup.showPinLoginPopUp(
        navigatorKey.currentContext!, userId, userPin)); 
      return;
    }
    Navigation.goToPinLogin(
      navigatorKey.currentContext!,
      userId,
      userPin: userPin,
      makeFirst: true,
      onPinSucess: () async {
        switch (message.data[AppConstants.onClickAction]) {
          case AppConstants.missedCall:
            openVaudeoLog(navigatorKey.currentContext!, false);
            break;
          case AppConstants.programVideoUploaded:
          case AppConstants.programStudyPostAdded:
          case AppConstants.programSeek:
            Navigation.goToSeek(navigatorKey.currentContext!,programId: message.data[AppConstants.programId], prefillSearch: message.data[AppConstants.programTitle]);
          break;
          case AppConstants.seshSeek:
            Navigation.goToSeek(navigatorKey.currentContext!,seshId: message.data[AppConstants.seshId], prefillSearch: message.data[AppConstants.seshTitle]);
          break;
          case AppConstants.goToProfile:
            Navigation.openProfile(navigatorKey.currentContext!,
                userId: message.data[AppConstants.id], startPageIndex: 0);
            break;
          case AppConstants.dashPopUp:
            Navigation.openProfile(navigatorKey.currentContext!,
                userId: message.data[AppConstants.id], startPageIndex: 1, isDashPU: true);
            break;
          case AppConstants.pChatField:
            Navigation.goToPchat(navigatorKey.currentContext!, userId: userId);
            break;
          case AppConstants.upcoming:
            Navigation.openProfile(navigatorKey.currentContext!,
                userId: userId, initialIndex: 1);
            break;
          case AppConstants.villagePostFlexed:
          case AppConstants.villagePostBcasted:
          case AppConstants.villagePostResponded:
          case AppConstants.villageResponseReplied:
            bool showReplySpu = message.data[AppConstants.onClickAction] == AppConstants.villageResponseReplied;
            Navigation.goToVillage(navigatorKey.currentContext!, userId: userId);
            Navigation.goToVillagePostFSP(
              navigatorKey.currentContext!,
              postId: message.data[AppConstants.id],
              userId: userId,
              showReplySpu: showReplySpu,
              responseId: message.data[AppConstants.responseId]);
            break;
          case AppConstants.videoCommented:
          case AppConstants.videoQuestioned:
          case AppConstants.videoCommentReplied:
          case AppConstants.videoQuestionReplied:
          case AppConstants.videoBcasted:
            int initialIndex = message.data[AppConstants.userType] == AppConstants.expert ? 3 : 2;
            Navigation.openProfile(navigatorKey.currentContext!,userId: message.data[AppConstants.userId], startPageIndex: initialIndex, initialSearchQuery: message.data[AppConstants.title]);
            break;
          case AppConstants.studyCommented:
          case AppConstants.studyQuestioned:
          case AppConstants.studyCommentReplied:
          case AppConstants.studyQuestionReplied:
          case AppConstants.studyBcasted:
            Navigation.openProfile(navigatorKey.currentContext!,userId: message.data[AppConstants.userId], startPageIndex: 2, initialSearchQuery: message.data[AppConstants.title]);
            break;
          default:
            debugPrint('unknown value');
            break;
        }
      },
    );
  }
}

void listenForCallStatus(String callId) {
  const callLogs = 'call_logs';
  final callLogsCollection = FirebaseFirestore.instance.collection(callLogs);
  subscription = callLogsCollection.doc(callId).snapshots().listen((snapshot) {
    if (snapshot.exists) {
      var status = snapshot.data()?[AppConstants.status];
      if (status != CallStatus.dialled.name) {
        stopRingtone();
        AwesomeNotifications().cancel(10);
        subscription?.cancel();
        return;
      }
    }
  });
}

void playRingtone() => FlutterRingtonePlayer().play(
    fromAsset: Assets.receiverRingTone,
    looping: true,
  );

void stopRingtone() => FlutterRingtonePlayer().stop();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  if (message.data[AppConstants.notificationType] != null &&
      message.data[AppConstants.notificationType] == AppConstants.call) {
    bool isVideoCall = CallType.values[int.parse(message.data[AppConstants.callType])] ==
        CallType.videoCall;
    await Future.delayed(AppConstants.waitUntilLogin);
    AwesomeNotifications().cancelAll();
    AwesomeNotifications().createNotification(
      content: NotificationContent(    
         id: 10,
        locked: true,
        category: NotificationCategory.Call,
        backgroundColor: AppColors.mainAccent,
        fullScreenIntent: true,
        wakeUpScreen: true,
        autoDismissible: false,
        displayOnBackground: true,
        displayOnForeground: true,
        criticalAlert: true,
        channelKey: "basic_channel",
        title: message.notification?.title ?? 'Incoming Call',
        body: message.notification?.body ?? 'Incoming Call',
        payload: {
          AppConstants.callerId: message.data[AppConstants.callerId],
          AppConstants.receiverId: message.data[AppConstants.receiverId],
          AppConstants.callId: message.data[AppConstants.callId],
        },
      ),
      actionButtons: [
        NotificationActionButton(
            key: 'ACCEPT',
            label: 'Accept',
            icon: isVideoCall
                ? "resource://drawable/ic_accept_video"
                : "resource://drawable/ic_accept",
            color: AppColors.acceptGreen),
        NotificationActionButton(
            key: 'DECLINE',
            label: 'Decline',
            icon: "resource://drawable/ic_decline",
            autoDismissible: true,
            actionType: ActionType.DismissAction,
            color: AppColors.red),
      ],
    );
    playRingtone();
    listenForCallStatus(message.data[AppConstants.callId]);
    return;
  }

  debugPrint('A new onBackgroundMessage event was published!');
  debugPrint(message.notification?.body);
}
