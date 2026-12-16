import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire3/geoflutterfire3.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/controllers/firebase/bcryption.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/call_log.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/objects/fave.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/invitable_group.dart';
import 'package:mura/objects/notification/enums/notification_action.dart';
import 'package:mura/objects/participant.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/objects/track_data.dart';
import 'package:collection/collection.dart';

extension UserTypeExtension on String {
  List<String> get databaseAddressParts => split(AppConstants.databaseAddressDelimeter);
}

enum VillageReplyType { video, study, post }

enum VillageReplyLevel { topLevel, subCollection, responses, responsesToResponses }


/// Calculates group averages for a list of [TrackData] objects.
///
/// Returns a map with keys:
/// - [AppConstants.avgTime]: formatted average duration (HH:mm:ss)
/// - [AppConstants.avgDistance]: average distance (2 decimals)
/// - [AppConstants.avgSpeed]: average speed (2 decimals)
/// - [AppConstants.avgElevation]: average elevation (1 decimal)
/// - [AppConstants.avgPace]: average pace (2 decimals)
/// - [AppConstants.avgCalories]: average calories (no decimals)
///
/// If [trackDataList] is empty, all values are set to '-'.
Map<String, String> calculateGroupAverages(List<TrackData> trackDataList) {
  if (trackDataList.isEmpty) {
    return {
      AppConstants.avgTime: '-',
      AppConstants.avgDistance: '-',
      AppConstants.avgSpeed: '-',
      AppConstants.avgElevation: '-',
      AppConstants.avgPace: '-',
      AppConstants.avgCalories: '-',
    };
  }

  String formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }

  final avgDuration = trackDataList.map((t) => t.duration.inSeconds).average;
  final avgDistance = trackDataList.map((t) => t.distance).average;
  final avgSpeed = trackDataList.map((t) => t.maxSpeed).average;
  final avgElevation = trackDataList.map((t) => t.maxElevation).average;
  final avgPace = trackDataList.map((t) {
    final parsed = double.tryParse(t.pace.toString());
    return parsed ?? 0.0;
  }).average;
  final avgCalories = trackDataList.map((t) => t.calories).average;

  return {
    AppConstants.avgTime: formatDuration(Duration(seconds: avgDuration.round())),
    AppConstants.avgDistance: avgDistance.toStringAsFixed(2),
    AppConstants.avgSpeed: avgSpeed.toStringAsFixed(2),
    AppConstants.avgElevation: avgElevation.toStringAsFixed(1),
    AppConstants.avgPace: avgPace.toStringAsFixed(2),
    AppConstants.avgCalories: avgCalories.toStringAsFixed(0),
  };
}

class Database {
  late String userId;

  Database({this.userId = ""});

  final _usersCollection = AppConstants.users;
  final _usersRecentlyViewedVideosSubCollection = AppConstants.recentlyViewedVideos;
  final _usersRecentlyViewedStudysSubCollection = "recently_viewed_studys";
  final _visitedUsersSubCollection = "visited_users";
  final _usersInviteGroupsSeshSubCollection = "invite_groups_sesh";
  final _usersInviteGroupsProgramSubCollection = "invite_groups_program";
  final _chatsCollection = "messaging";
  final _padCollection = "pad_notes";
  final _messagesSubCollection = "messages";
  final _seshProgramChatsCollection = "sesh_program_messaging";
  final _savedMessagesCollection = 'saved_messages';
  final _credentialsCollection = "credentials";
  final _leadersCollection = "leaders";
  final _goalsCollection = AppConstants.goals;
  final _pchatCollection = "Pchat";
  final _studyCollection = "studys";
  final _studySubCollection = "studys";
  final _studyResponsesSubCollection = "responses";
  final _studyResponsesToResponsesSubCollection = "study_response_replies";
  final _profileVideosCollection = AppConstants.videos;
  final _profileVideosSubCollection = AppConstants.videos;
  final _profileVideoResponsesSubCollection = "responses";
  final _profileVideoResponsesToResponsesSubCollection = "video_response_replies";
  final _villageCollection = "village";
  final _dashCollection = "dash";
  final _villagePostsCollection = AppConstants.posts;
  final _villagePostsSubCollection = AppConstants.posts;
  final _villagePostsResponsesSubCollection = "responses";
  final _villagePostsResponsesToResponsesSubCollection = "post_response_replies";
  final _seshCollection = AppConstants.seshes;
  final _chatParticipantsSubCollection = AppConstants.participants;
  final _programCollection = AppConstants.program;
  final _fcmTokenCollection = "fcm_tokens";
  final _programPollsCollection = "program_polls";
  final _presenceCollection = AppConstants.presence;
  final _notificationsCollection = "notifications";
  final _notificationsSubCollection = "notifications";
  final _smsInvitesCollection = "sms_invites";
  final _emailInvitesCollection = "email_invites";
  final _callLogsCollection = "call_logs";
  final _userPinCollection = "encrypted_pin";
  final _userFavesCollection = AppConstants.faves;
  final _userbelieversCollection = AppConstants.believers;
  final _userbelievingCollection = "believing";
  final _userMotivatorsCollection = AppConstants.motivators;
  final _userMotivatingCollection = "motivating";
  final _firstName = 'first_name';
  final _middleInitial = 'middle_initial';
  final _lastName = 'last_name';
  final _basedInStateOrigin = 'based_in_state_region';
  final _motivatorsList = 'motivators_list';
  final _basedInCountry = 'based_in_country';
  final _phoneNumber = 'phone_number';
  final _villagePostCollection = "village_posts";

  Future<void> updateAuthorsNumServed({required String authorId, required String clientId}) async {
    DocumentSnapshot snapshot = await downloadUserInfo(userId: authorId);
    UserInfo authorsUserInfo = UserInfo.fromSnapshot(snapshot);
    bool changedSet = authorsUserInfo.helpedTrained!.add(clientId);
    if (changedSet) await updateUserNumServed(id: authorId, update: authorsUserInfo.helpedTrained!);
  }

  Future<void> updateUserNumServed({String? id, required Set<String> update}) =>
      updateDocumentField(
          collection: _usersCollection,
          docId: id ?? userId,
          update: {AppConstants.helpedTrained: update});

  Future<void> updateUserInfoSeries({String? id, required Map<String, dynamic> update}) =>
      updateDocumentField(
          collection: _usersCollection,
          docId: id ?? userId,
          update: {AppConstants.infoSeries: update});
  Future<void> updateUserChecklist({String? id, required Map<String, dynamic> update}) =>
      updateDocumentField(
          collection: _usersCollection,
          docId: id ?? userId,
          update: {AppConstants.checklist: update});
  Future<void> addUserFavouriteLocation({String? id, required Map<String, dynamic> value}) =>
      appendValueToDocumentList(
        collection: _usersCollection,
        docId: userId,
        fieldKey: AppConstants.starredLocations,
        update: value,
      );

  Future<void> updateUserNotification(Map<String, dynamic> update) => updateSubCollectionDocument(
      collection: _notificationsCollection,
      documentId: userId,
      subCollection: _notificationsSubCollection,
      subDocumentId: update[AppConstants.id],
      update: update);
  Future<void> markAllUserNotificationsAsRead() => _updateAllSubCollectionDocuments(
      collection: _notificationsCollection,
      documentId: userId,
      subCollection: _notificationsSubCollection,
      update: {AppConstants.alreadyRead: true});
  Stream downloadUserNotifications() => getSubCollection(
      method: DownloadMethod.stream,
      collection: _notificationsCollection,
      docId: userId,
      subCollection: _notificationsSubCollection);

  Future<void> updateUserHealthCard(
          {required String healthCardUserId, required Map<String, dynamic> healthCardUpdate}) =>
      updateUserDocumentField(
          collection: _usersCollection, update: {AppConstants.healthCard: healthCardUpdate});

  Future<void> uploadUserRecentlyViewedVideo(
          {required String viewUserId, required Map<String, dynamic> view}) =>
      uploadNewSubCollectionDocument(
          collection: _usersCollection,
          document: viewUserId,
          subCollection: _usersRecentlyViewedVideosSubCollection,
          value: view,
          subDocument: view[AppConstants.id]);
  Future<void> updateUserRecentlyViewedVideo(
          {required String viewUserId, required Map<String, dynamic> view}) =>
      updateSubCollectionDocument(
          collection: _usersCollection,
          documentId: viewUserId,
          subCollection: _usersRecentlyViewedVideosSubCollection,
          subDocumentId: view[AppConstants.id],
          update: view);
  Future<void> deleteUserRecentlyViewedVideo(
          {required String viewUserId, required String viewId}) =>
      deleteSubDocument(
          collection: _usersCollection,
          documentId: viewUserId,
          subCollection: _usersRecentlyViewedVideosSubCollection,
          subDocumentId: viewId);
  Future downloadUserRecentlyViewedVideos({required String viewUserId}) => getSubCollection(
      collection: _usersCollection,
      docId: viewUserId,
      method: DownloadMethod.future,
      subCollection: _usersRecentlyViewedVideosSubCollection);

  Future<void> uploadUserRecentlyViewedStudy(
          {required String viewUserId, required Map<String, dynamic> view}) =>
      uploadNewSubCollectionDocument(
          collection: _usersCollection,
          document: viewUserId,
          subCollection: _usersRecentlyViewedStudysSubCollection,
          value: view,
          subDocument: view[AppConstants.id]);
  Future<void> updateUserRecentlyViewedStudy(
          {required String viewUserId, required Map<String, dynamic> view}) =>
      updateSubCollectionDocument(
          collection: _usersCollection,
          documentId: viewUserId,
          subCollection: _usersRecentlyViewedStudysSubCollection,
          subDocumentId: view[AppConstants.id],
          update: view);
  Future<void> deleteUserRecentlyViewedStudy(
          {required String viewUserId, required String viewId}) =>
      deleteSubDocument(
          collection: _usersCollection,
          documentId: viewUserId,
          subCollection: _usersRecentlyViewedStudysSubCollection,
          subDocumentId: viewId);
  Future downloadUserRecentlyViewedStudys({required String viewUserId}) => getSubCollection(
      collection: _usersCollection,
      docId: viewUserId,
      method: DownloadMethod.future,
      subCollection: _usersRecentlyViewedStudysSubCollection);

  Future<void> updateUserFolders(List<Map<String, dynamic>> folders, {required bool isVideo}) =>
      updateUserDocumentField(
          collection: _usersCollection,
          update: {isVideo ? AppConstants.videoFolders : AppConstants.studyFolders: folders});

  Future<void> inviteSGToProgram({required String programId, required String sgUserId}) async {
    await updateDocumentField(
        collection: _programCollection,
        docId: programId,
        update: {AppConstants.invitedSpecialGuest: sgUserId},
        mergeOrCreate: true);
    await appendValueToDocumentList(
        collection: _usersCollection,
        docId: sgUserId,
        fieldKey: AppConstants.programSGInvites,
        update: programId,
        assignId: false);
  }

  Future<void> addSGToProgram({required String programId, required String sgUserId}) async {
    await updateProgram(
        programId, {AppConstants.specialGuest: sgUserId, AppConstants.invitedSpecialGuest: null});
    await deleteDocumentListValue(
        collection: _usersCollection,
        docId: sgUserId,
        fieldKey: AppConstants.programSGInvites,
        valueId: programId,
        rawMatch: true);
  }

  void bcastMessageToPrograms({required List<String> programIds, required String messageText}) {
    ChatMessage message =
        ChatMessage(author: userId, content: messageText, datetime: TimeStamp.now());
    for (String chatId in programIds) {
      uploadSeshProgramChatMessage(chatId: chatId, message: message.toMap(), onDone: (docId) {});
    }
  }

  void bcastMessageToSeshes({required List<String> seshIds, required String messageText}) {
    ChatMessage message =
        ChatMessage(author: userId, content: messageText, datetime: TimeStamp.now());
    for (String chatId in seshIds) {
      uploadSeshProgramChatMessage(chatId: chatId, message: message.toMap(), onDone: (docId) {});
    }
  }

  Future<void> reorderUserSeshProgramsList(List<String> seshprogramsList, bool isSesh) async {
    String collection = isSesh ? _seshCollection : _programCollection;
    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (int i = 0; i < seshprogramsList.length; i++) {
      batch.set(FirebaseFirestore.instance.collection(collection).doc(seshprogramsList[i]),
          {AppConstants.rank: i}, SetOptions(merge: true));
    }
    await batch.commit();
  }

  Query<Map<String, dynamic>> searchUsers({required String name, required String accountType}) {
    name = name.trim().toLowerCase();
    CollectionReference<Map<String, dynamic>> collection =
        FirebaseFirestore.instance.collection(_usersCollection);
    if (name.isEmpty) {
      return collection
          .where(AppConstants.firstNameLower, isEqualTo: name)
          .where(AppConstants.firstNameLower, isNotEqualTo: name);
    }
    if (accountType.isEmpty) {
      return collection
          .where(Filter.or(
            Filter.and(Filter(AppConstants.firstNameLower, isGreaterThanOrEqualTo: name),
                Filter(AppConstants.firstNameLower, isLessThanOrEqualTo: "$name\uf7ff")),
            Filter.and(Filter(AppConstants.lastNameLower, isGreaterThanOrEqualTo: name),
                Filter(AppConstants.lastNameLower, isLessThanOrEqualTo: "$name\uf7ff")),
          ))
          .orderBy(AppConstants.firstNameLower)
          .orderBy(AppConstants.lastNameLower);
    }
    if (accountType == AppConstants.business) {
      return collection
          .where(AppConstants.userType, isEqualTo: accountType)
          .where(AppConstants.businessNameLower, isGreaterThanOrEqualTo: name)
          .where(AppConstants.businessNameLower, isLessThanOrEqualTo: "$name\uf7ff")
          .orderBy(AppConstants.businessNameLower);
    }
    return collection
        .where(Filter.and(
            Filter(AppConstants.userType, isEqualTo: accountType),
            Filter.or(
              Filter.and(Filter(AppConstants.firstNameLower, isGreaterThanOrEqualTo: name),
                  Filter(AppConstants.firstNameLower, isLessThanOrEqualTo: "$name\uf7ff")),
              Filter.and(Filter(AppConstants.lastNameLower, isGreaterThanOrEqualTo: name),
                  Filter(AppConstants.lastNameLower, isLessThanOrEqualTo: "$name\uf7ff")),
            )))
        .orderBy(AppConstants.firstNameLower)
        .orderBy(AppConstants.lastNameLower);
  }

  Future<Map<String, Map<String, dynamic>>> downloadListOfUserInfos(
          {required List<String> userIds}) =>
      getListOfDocumentsFromListWithId(collection: _usersCollection, documentIds: userIds);
  Future<Map<String, Map<String, dynamic>>> downloadListOfUserCredentials(
          {required List<String> userIds}) =>
      getListOfDocumentsFromListWithId(collection: _credentialsCollection, documentIds: userIds);

  Future<List<Fave>> downloadStudyTypeUserFaves({required String id}) async {
    final List<Fave> listOfFaves = [];

    final response = await FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(id)
        .collection(_userFavesCollection)
        .where(AppConstants.type, isEqualTo: AppConstants.study)
        .get();

    for (var doc in response.docs) {
      listOfFaves.add(Fave.fromSnapshot(doc));
    }

    return listOfFaves;
  }

  Future<QuerySnapshot> getListOfUserJoinSesh(String? userId) => getCollection(
      method: DownloadMethod.future,
      collection: _seshCollection,
      filterBy: (collection) =>
          collection.where(AppConstants.participantIds, arrayContains: userId ?? this.userId));
  Future<QuerySnapshot> getListOfUserJoinProgram(String? userId) => getCollection(
      method: DownloadMethod.future,
      collection: _programCollection,
      filterBy: (collection) =>
          collection.where(AppConstants.participantIds, arrayContains: userId ?? this.userId));

  Future<Map<String, Map<String, dynamic>>> downloadListOfSeshes(List<String> seshIds) =>
      getListOfDocumentsFromListWithId(collection: _seshCollection, documentIds: seshIds);
  Future<Map<String, Map<String, dynamic>>> downloadListOfPrograms(List<String> programIds) =>
      getListOfDocumentsFromListWithId(collection: _programCollection, documentIds: programIds);

  Future<void> addUserFave({String? id, required Map<String, dynamic> faveAsMap}) async {
    final faveId = faveAsMap[AppConstants.id];
    // faveAsMap.remove(AppConstants.id);
    await appendValueToDocumentList(
        collection: _usersCollection,
        docId: id ?? userId,
        fieldKey: AppConstants.favesList,
        update: faveId,
        assignId: false);
    await uploadNewSubCollectionDocument(
        collection: _usersCollection,
        document: id ?? userId,
        subCollection: _userFavesCollection,
        subDocument: faveId,
        value: faveAsMap);
  }

  Future<void> addUserReport({String? id, required Map<String, dynamic> reportAsMap}) =>
      appendValueToDocumentList(
          collection: _usersCollection,
          docId: id ?? userId,
          fieldKey: AppConstants.reports,
          update: reportAsMap,
          assignId: false);
  void removeUserFave({String? id, required String faveIdToRemove}) {
    deleteDocumentListValue(
        collection: _usersCollection,
        docId: id ?? userId,
        fieldKey: AppConstants.favesList,
        rawMatch: true,
        valueId: faveIdToRemove);
    deleteSubDocument(
        collection: _usersCollection,
        subCollection: _userFavesCollection,
        documentId: id ?? userId,
        idBreakdown: false,
        subDocumentId: faveIdToRemove);
  }

  Future<void> removeUserFaveLocation({String? id, required String faveLocationToRemove}) =>
      deleteDocumentListValue(
          collection: _usersCollection,
          docId: userId,
          fieldKey: AppConstants.starredLocations,
          valueId: faveLocationToRemove,
          customMatchKey: AppConstants.placeId,
          rawMatch: false);
  Future<void> showUserActive() =>
      _uploadUserPresence({AppConstants.presence: true, AppConstants.lastSeen: TimeStamp.now()});
  Future<void> showUserInctive() =>
      _uploadUserPresence({AppConstants.presence: false, AppConstants.lastSeen: TimeStamp.now()});
  Future<void> _uploadUserPresence(Map<String, dynamic> presence) => uploadUserDocument(
      collection: _presenceCollection, content: {AppConstants.presence: presence});

  Future<String?> believeUser(
      {required Map<String, dynamic> userTobelieve, required Map<String, dynamic> thisUser}) async {
    await appendValueToDocumentList(
        collection: _usersCollection,
        docId: userTobelieve[AppConstants.id],
        fieldKey: AppConstants.believersList,
        update: thisUser[AppConstants.id],
        assignId: false,
        ignoreDupes: true);

    await uploadNewSubCollectionDocument(
        collection: _usersCollection,
        document: userTobelieve[AppConstants.id],
        subCollection: _userbelieversCollection,
        value: thisUser,
        subDocument: thisUser[AppConstants.id]);

    await appendValueToDocumentList(
        collection: _usersCollection,
        docId: thisUser[AppConstants.id],
        fieldKey: AppConstants.believingList,
        update: userTobelieve[AppConstants.id],
        assignId: false,
        ignoreDupes: true);

    await uploadNewSubCollectionDocument(

      collection: _usersCollection, 
      document: thisUser[AppConstants.id], 
      subCollection: _userbelievingCollection, 
      value: userTobelieve, 
      subDocument: userTobelieve[AppConstants.id]);


    return null;
  }

  Future<String?> motivateUser(
      {required Map<String, dynamic> userToMotivate,
      required Map<String, dynamic> thisUser}) async {
    appendValueToDocumentList(
        collection: _usersCollection,
        docId: userToMotivate[AppConstants.id],
        fieldKey: AppConstants.motivatorsList,
        update: thisUser[AppConstants.id],
        ignoreDupes: true,
        assignId: false);

    uploadNewSubCollectionDocument(
        collection: _usersCollection,
        document: userToMotivate[AppConstants.id],
        subCollection: _userMotivatorsCollection,
        value: thisUser,
        subDocument: thisUser[AppConstants.id]);

    appendValueToDocumentList(

      collection: _usersCollection, 
      docId: thisUser[AppConstants.id], 
      fieldKey: AppConstants.motivatingList, 
      update: userToMotivate[AppConstants.id], 
      ignoreDupes: true,
      assignId: false);

    uploadNewSubCollectionDocument(
      collection: _usersCollection, 
      document: thisUser[AppConstants.id], 
      subCollection: _userMotivatingCollection, 
      value: userToMotivate, 
      subDocument: userToMotivate[AppConstants.id]);


    return null;
  }

  Future<void> updateUserMotivater(
          {required String currentUserId,
          required String motivateUserId,
          required Map<String, dynamic> motivatorValue}) =>
      updateSubCollectionDocument(
          collection: _usersCollection,
          documentId: currentUserId,
          subCollection: _userMotivatorsCollection,
          subDocumentId: motivateUserId,
          update: motivatorValue);

  Future<void> updateMotivatorRelation(
      {required String currentUserId,
      required String motivateUserId,
      required String relation}) async {
    updateSubCollectionDocument(
        collection: _usersCollection,
        documentId: currentUserId,
        subCollection: _userMotivatorsCollection,
        subDocumentId: motivateUserId,
        update: {AppConstants.relation: relation});
    updateSubCollectionDocument(
        collection: _usersCollection,
        documentId: motivateUserId,
        subCollection: _userMotivatingCollection,
        subDocumentId: currentUserId,
        update: {AppConstants.relation: relation});
  }

  void sendMotivateRequest({required String requestedUserId, required String thisUserId}) {
    appendValueToDocumentList(
        collection: _usersCollection,
        docId: requestedUserId,
        fieldKey: AppConstants.pendingMotivatorRequestsReceived,
        update: thisUserId,
        assignId: false);
    appendValueToDocumentList(
        collection: _usersCollection,
        docId: thisUserId,
        fieldKey: AppConstants.pendingMotivatorRequestsSent,
        update: requestedUserId,
        assignId: false);
  }

  void sendbelieveRequest({required String requestedUserId, required String thisUserId}) {
    appendValueToDocumentList(
        collection: _usersCollection,
        docId: requestedUserId,
        fieldKey: AppConstants.pendingbelieveRequestsReceived,
        update: thisUserId,
        assignId: false);
    appendValueToDocumentList(
        collection: _usersCollection,
        docId: thisUserId,
        fieldKey: AppConstants.pendingbelieveRequestsSent,
        update: requestedUserId,
        assignId: false);
  }

  void removeMotivateRequest({required String userIdToUnMotivate, required String thisUserId}) {
    deleteDocumentListValue(
        collection: _usersCollection,
        docId: userIdToUnMotivate,
        fieldKey: AppConstants.pendingMotivatorRequestsSent,
        valueId: thisUserId,
        rawMatch: true);
    deleteDocumentListValue(
        collection: _usersCollection,
        docId: thisUserId,
        fieldKey: AppConstants.pendingMotivatorRequestsReceived,
        valueId: userIdToUnMotivate,
        rawMatch: true);
  }

  void removeBelieveRequest({required String userIdToDisbelieve, required String thisUserId}) {
    deleteDocumentListValue(
        collection: _usersCollection,
        docId: userIdToDisbelieve,
        fieldKey: AppConstants.pendingbelieveRequestsSent,
        valueId: thisUserId,
        rawMatch: true);
    deleteDocumentListValue(
        collection: _usersCollection,
        docId: thisUserId,
        fieldKey: AppConstants.pendingbelieveRequestsReceived,
        valueId: userIdToDisbelieve,
        rawMatch: true);
  }

  void disbelieveUser({required String userIdToDisbelieve, String? disbelievingUserId}) {
    deleteDocumentListValue(
        collection: _usersCollection,
        docId: userIdToDisbelieve,
        fieldKey: AppConstants.believersList,
        valueId: disbelievingUserId ?? userId,
        rawMatch: true);

    deleteSubDocument(
      collection: _usersCollection,
      documentId: userIdToDisbelieve,
      subCollection: _userbelieversCollection,
      subDocumentId: disbelievingUserId ?? userId,
      idBreakdown: false,
    );

    deleteDocumentListValue(
        collection: _usersCollection,
        docId: disbelievingUserId ?? userId,
        fieldKey: AppConstants.believingList,
        valueId: userIdToDisbelieve,
        rawMatch: true);

    deleteSubDocument(
      collection: _usersCollection,
      documentId: disbelievingUserId ?? userId,
      subCollection: _userbelievingCollection,
      subDocumentId: userIdToDisbelieve,
      idBreakdown: false,
    );
  }

  void unmotivateUser({required String userIdToUnmotivate, String? unMotivatingUserId}) {
    deleteDocumentListValue(
        collection: _usersCollection,
        docId: userIdToUnmotivate,
        fieldKey: AppConstants.motivatorsList,
        valueId: unMotivatingUserId ?? userId,
        rawMatch: true);

    deleteSubDocument(
      collection: _usersCollection,
      documentId: userIdToUnmotivate,
      subCollection: _userMotivatorsCollection,
      subDocumentId: unMotivatingUserId,
      idBreakdown: false,
    );

    deleteDocumentListValue(
        collection: _usersCollection,
        docId: unMotivatingUserId ?? userId,
        fieldKey: AppConstants.motivatingList,
        valueId: userIdToUnmotivate,
        rawMatch: true);

    deleteSubDocument(
      collection: _usersCollection,
      documentId: unMotivatingUserId,
      subCollection: _userMotivatingCollection,
      subDocumentId: userIdToUnmotivate,
      idBreakdown: false,
    );
  }

  uploadUserInfo(Map<String, dynamic> userInfo) =>
      uploadUserDocument(collection: _usersCollection, content: userInfo);
  uploadCredentials(Map<String, dynamic> credentials) =>
      uploadUserDocument(collection: _credentialsCollection, content: credentials);
  uploadLeaders(List<Map<String, dynamic>> leaders) =>
      uploadUserDocument(collection: _leadersCollection, content: {AppConstants.leaders: leaders});
  uploadSignupGoals(List<Map<String, dynamic>> goals) =>
      uploadUserDocument(collection: _goalsCollection, content: {AppConstants.goals: goals});

  // visited Documents
  Future<void> updateUserVisitedDocumentField(
          String visitedUserId, String fieldKey, dynamic updateValue) =>
      uploadNewSubCollectionDocument(
          collection: _usersCollection,
          subCollection: _visitedUsersSubCollection,
          document: visitedUserId,
          subDocument: userId,
          merge: true,
          value: {fieldKey: updateValue});
  Stream<DocumentSnapshot> getUserVisitedDocument(String visitedUserId) =>
      getSubCollectionDocumentStream(
          collection: _usersCollection,
          subCollection: _visitedUsersSubCollection,
          id: visitedUserId,
          idBreakdown: false,
          subDocumentId: userId);
  // saved and scheduled messages
  Future<void> uploadUsersNewSavedMessage(Map<String, dynamic> message,
          {Function(String)? onDone}) =>
      uploadNewCollectionDocument(
          collection: _savedMessagesCollection, value: message, onDone: onDone);

  Future<void> deleteUsersSavedMessage(String messageId) =>
      deleteDocument(collection: _savedMessagesCollection, document: messageId);

  Future<void> updateUsersSavedMessages(Map<String, dynamic> message, String messageId) =>
      updateDocumentField(collection: _savedMessagesCollection, docId: messageId, update: message);

  Stream getUserSavesMessages() => getCollectionQuery(
          collection: _savedMessagesCollection,
          queryFilter: (collection) => collection
              .where(AppConstants.author, isEqualTo: userId)
              .orderBy("${AppConstants.messages}.${AppConstants.utcDateTime}", descending: true))
      .snapshots();

  // pad Methods
  Future<void> uploadPadNote(
          {required Map<String, dynamic> padMap, Function(String padId)? onDone}) =>
      uploadNewCollectionDocument(collection: _padCollection, value: padMap, onDone: onDone);

  Stream<QuerySnapshot> getUsersPadNotes(String userId) => getCollectionQuery(
          collection: _padCollection,
          queryFilter: (collection) => collection.where(AppConstants.userId, isEqualTo: userId))
      .snapshots();

  Future<int> getUsersPadNotesCount(String userId) => getCollectionDocumentCount(
      collection: _padCollection,
      queryFilter: (collection) => collection.where(AppConstants.userId, isEqualTo: userId));

  Stream<DocumentSnapshot> getPadNoteStream(String padId) =>
      getDocumentStream(collection: _padCollection, document: padId);

  Future<void> updatePadNotes(
          {required String padId, required List<Map<String, dynamic>> padMap}) =>
      updateDocumentField(
          collection: _padCollection,
          docId: padId,
          update: {AppConstants.notes: padMap, AppConstants.updateUtcDateTime: DateTime.now()},
          mergeOrCreate: true);

  Future<void> updatePadTitle({required String padId, required String title}) =>
      updateDocumentField(
          collection: _padCollection,
          docId: padId,
          update: {AppConstants.title: title},
          mergeOrCreate: true);

  Future<void> updatePadlastSaved({required String padId}) => updateDocumentField(
      collection: _padCollection,
      docId: padId,
      update: {AppConstants.lastSeen: DateTime.now()},
      mergeOrCreate: true);

  Future<void> updatePadLock({required String padId, required bool isLocked}) =>
      updateDocumentField(
          collection: _padCollection,
          docId: padId,
          update: {AppConstants.isLocked: isLocked},
          mergeOrCreate: true);

  Future<void> deletePadeNote(String padId) =>
      deleteDocument(collection: _padCollection, document: padId);

  // Pchat methods
  Future createChat(
      {required List<String> userIds,
      String? title,
      required Function(String) onDone,
      bool isMuraChat = false}) async {
    bool isGroup = userIds.length > 1;
    List<String> userIdsCopy = userIds.followedBy([userId]).toList();
    await uploadNewCollectionDocument(
      collection: _chatsCollection,
      value: ChatRoom(
              title: title ?? "",
              hasTitle: title != null && title.isNotEmpty,
              chatId: "",
              combinedId: isGroup
                  ? null
                  : "$userId${AppConstants.databaseAddressDelimeter}${userIds.first}",
              author: userId,
              participants: userIdsCopy,
              isGroupChat: isGroup,
              isMuraChat: isMuraChat)
          .toMap(false),
      onDone: (chatId) async {
        for (String user in userIdsCopy) {
          await _joinChat(userId: user, chatId: chatId);
        }
        onDone(chatId);
      },
    );
  }

  Future _joinChat({required String userId, required String chatId}) =>
      uploadNewSubCollectionDocument(
        collection: _pchatCollection,
        document: userId,
        subCollection: _pchatCollection,
        subDocument: chatId,
        value: ParticipantInfo(
          chatId: chatId,
          userId: userId,
          isActive: false,
          dateJoinedChat: TimeStamp.now(),
          dateleaveChat: null,
          hasUnreadMesssages: false,
          isStarred: false,
          isExpelled: null,
          lastMessage: null,
          lastOpened: null,
        ).toMap(),
      );
  Future<void> addUserTochat({required String userToAddId, required String chatId}) async {
    updateDocumentField(collection: _chatsCollection, docId: chatId, update: {
      AppConstants.participantIds: FieldValue.arrayUnion([userToAddId])
    });
    _joinChat(userId: userId, chatId: chatId);
  }

  Future<void> startChatWithMura() => createChat(
      userIds: [AppConstants.muraAccountId], onDone: (String userId) {}, isMuraChat: true);
  Future<void> removeUserFromChat(
      {required String chatId, required String userToRemoveId, bool isExpelled = false}) async {
    await updateDocumentField(collection: _chatsCollection, docId: chatId, update: {
      AppConstants.participantIds: FieldValue.arrayRemove([userToRemoveId])
    });
    await updateSubCollectionDocument(
        collection: _pchatCollection,
        documentId: userToRemoveId,
        subCollection: _pchatCollection,
        subDocumentId: chatId,
        update: {
          AppConstants.dateleaveChat: TimeStamp.now(),
          AppConstants.isExpelled: isExpelled,
        });
  }

  Future<void> deleteChat({required String chatId}) => deleteSubDocument(
      collection: _pchatCollection,
      documentId: userId,
      subCollection: _pchatCollection,
      subDocumentId: chatId,
      idBreakdown: false);

  Future<Map<String, dynamic>?> otherUserChattingWithCurrentUser(String otherId) async {
    List<String> combinedId = [
      "$userId${AppConstants.databaseAddressDelimeter}$otherId",
      "$otherId${AppConstants.databaseAddressDelimeter}$userId"
    ];
    QuerySnapshot snapshot = await getCollectionQuery(
        collection: _chatsCollection,
        queryFilter: (collection) =>
            collection.where(AppConstants.combinedId, whereIn: combinedId)).get();
    if (snapshot.docs.isEmpty) return null;
    return DatabaseCleaningMethods.purifyDatabaseSnapshot(snapshot.docs.first, assignId: true);
  }

  Future<int> get getUserUnreadChatsCount => getCollectionDocumentCount(
      collection: _pchatCollection,
      id: userId,
      subCollection: _pchatCollection,
      queryFilter: (collection) =>
          collection.where(AppConstants.hasUnreadMessages, isEqualTo: true));

  Future<void> uploadChatMessage(
          {required String chatId,
          required Map<String, dynamic> message,
          required Function(String docId) onDone}) =>
      uploadNewSubCollectionDocument(
          collection: _chatsCollection,
          document: chatId,
          subCollection: _messagesSubCollection,
          value: message,
          onDone: onDone);
  Future<void> uploadMuraChatMessage(
      {required Map<String, dynamic> message, required Function(String docId) onDone}) async {
    String? muraChatId = await getMuraChatId;
    if (muraChatId == null) {
      await startChatWithMura();
      muraChatId = await getMuraChatId;
    }
    if (muraChatId != null) {
      uploadChatMessage(chatId: muraChatId, message: message, onDone: onDone);
      updateChatLastMessage(
          chatId: muraChatId,
          participantsIds: [userId, AppConstants.muraAccountId],
          message: message);
    }
  }

  Future<void> updateChatMessage(
          {required String chatId,
          required Map<String, dynamic> message,
          required String messageId}) =>
      updateSubCollectionDocument(
          collection: _chatsCollection,
          documentId: chatId,
          subCollection: _messagesSubCollection,
          subDocumentId: messageId,
          update: message);

  Future<void> deleteChatMessage(
          {required String chatId,
          required Map<String, dynamic> message,
          required String messageId}) =>
      deleteSubDocument(
          collection: _chatsCollection,
          documentId: chatId,
          subCollection: _messagesSubCollection,
          subDocumentId: messageId,
          idBreakdown: false);

  // get chat methods
  Future<String?> get getMuraChatId => getCollectionQuery(
          collection: _pchatCollection,
          id: userId,
          subCollection: _pchatCollection,
          queryFilter: (collection) =>
              collection.where(AppConstants.isMuraChat, isEqualTo: true)).get().then((snapshot) {
        if (snapshot.docs.isNotEmpty && snapshot.docs.first.exists) {
          return snapshot.docs.first.id;
        }
        return null;
      });

  Stream<DocumentSnapshot> getChatRoomStream(String chatId) =>
      getDocumentStream(collection: _chatsCollection, document: chatId);

  Stream<DocumentSnapshot> getChatInfoStream(String chatId, String memberId) =>
      getSubCollectionDocumentStream(
          collection: _pchatCollection,
          subCollection: _pchatCollection,
          id: memberId,
          subDocumentId: chatId,
          idBreakdown: false);

  Stream<DocumentSnapshot> getChatMessage(
          {required bool isSeshProgram, required String chatId, required String messageId}) =>
      getSubCollectionDocumentStream(
          collection: isSeshProgram ? _seshProgramChatsCollection : _chatsCollection,
          subCollection: _messagesSubCollection,
          id: chatId,
          subDocumentId: messageId,
          idBreakdown: false);
  Stream<QuerySnapshot> getStarredMessages({required bool isSeshProgram, required String chatId}) =>
      getCollectionQuery(
          collection: isSeshProgram ? _seshProgramChatsCollection : _chatsCollection,
          subCollection: _messagesSubCollection,
          id: chatId,
          queryFilter: (collection) =>
              collection.where(AppConstants.starredMemberId, arrayContains: userId)).snapshots();
  // update methods
  Future setChatStarred({required String chatId, required bool isStarred}) =>
      updateSubCollectionDocument(
          collection: _pchatCollection,
          documentId: userId,
          subCollection: _pchatCollection,
          subDocumentId: chatId,
          update: {AppConstants.isStarred: isStarred});

  Future<void> setChatLastOpened({required String chatId, required DateTime lastOpened}) =>
      updateSubCollectionDocument(
          collection: _pchatCollection,
          documentId: userId,
          subCollection: _pchatCollection,
          subDocumentId: chatId,
          update: {AppConstants.hasUnreadMessages: false, AppConstants.lastOpened: lastOpened});
  Future<void> updateChatLastMessage(
      {required String chatId,
      required List<String> participantsIds,
      required Map<String, dynamic> message,
      UserInfo? currentUser,
      ChatFilter? filters}) async {
    for (String memberId in participantsIds) {
      await getSubDocument(
              collection: _pchatCollection,
              subCollection: _pchatCollection,
              pathId: "$memberId${AppConstants.databaseAddressDelimeter}$chatId")
          .get()
          .then((snapshot) async {
        if (snapshot.exists) {
          Map<String, dynamic> rawdata = DatabaseCleaningMethods.purifyDatabaseSnapshot(snapshot);
          ParticipantInfo memberInfo = ParticipantInfo.fromMap(rawdata);
          if (memberInfo.isExpelled == null && memberInfo.dateleaveChat == null) {
            if (currentUser != null) {
              // if current user has bussiness account
              if (currentUser.getUserType() == UserType.business) {
                filters = ChatFilter.business;
              } else if (filters == null) {
                DocumentSnapshot memberSnapshot = await downloadUserInfo(userId: memberId);
                UserInfo memberInfo = UserInfo.fromSnapshot(memberSnapshot);
                // if current user is a client
                for (String programId in memberInfo.programs ?? []) {
                  if (currentUser.joinedPrograms?.contains(programId) ?? false) {
                    filters = ChatFilter.client;
                  }
                }

                // if current user is a believer
                if (filters == null &&
                    (currentUser.believingList?.contains(message[AppConstants.author]) ?? false)) {
                  filters = ChatFilter.believer;
                }
              }
            }
            await updateSubCollectionDocument(
                collection: _pchatCollection,
                documentId: memberId,
                subCollection: _pchatCollection,
                subDocumentId: chatId,
                update: {
                  AppConstants.hasUnreadMessages: true,
                  AppConstants.filterTag: filters?.toString() ?? rawdata[AppConstants.filterTag],
                  AppConstants.lastMessage: message
                });
          }
        }
      });
    }
  }

  Future<bool> updateChatTitle({required String chatId, required String title}) =>
      updateDocumentField(
          collection: _chatsCollection, docId: chatId, update: {AppConstants.title: title});
  // other methods
  Future<bool> updateUserGoals(List<Map<String, dynamic>> goals) =>
      updateUserDocumentField(collection: _goalsCollection, update: {AppConstants.goals: goals});
  Future<bool> updateUserAvatar(String downloadUrl) => updateUserDocumentField(
      collection: _usersCollection, update: {AppConstants.avatar: downloadUrl});
  Future<bool> updateUserLinks(Map<String, dynamic> socialLinks) => updateUserDocumentField(
      collection: _usersCollection, update: {AppConstants.socialLinks: socialLinks});
  Future<bool> updateDashAvatar(String downloadUrl) => updateUserDocumentField(
      collection: _dashCollection, update: {AppConstants.avatar: downloadUrl}, mergeOrCreate: true);
  Future<bool> updateDashPhilosophy(String value) => updateUserDocumentField(
      collection: _dashCollection, update: {AppConstants.philosophy: value}, mergeOrCreate: true);
  Future<bool> updateDashIntroVideo(String value) => updateUserDocumentField(
      collection: _dashCollection, update: {AppConstants.introVideo: value}, mergeOrCreate: true);
  Future<bool> updateDashExperience(Map<String, dynamic> value) => updateUserDocumentField(
      collection: _dashCollection, update: {AppConstants.experience: value}, mergeOrCreate: true);
  Future<bool> updateDashTrained(Map<String, dynamic> value) => updateUserDocumentField(
      collection: _dashCollection, update: {AppConstants.trained: value}, mergeOrCreate: true);
  Future<bool> updateDashIdentityVerificationPhoto(Map<String, dynamic> value) =>
      updateUserDocumentField(
          collection: _dashCollection,
          update: {AppConstants.identityVerificationPhoto: value},
          mergeOrCreate: true);
  Future<bool> updateFcmToken(String value) => updateUserDocumentField(
      collection: _fcmTokenCollection, update: {AppConstants.fcmToken: value}, mergeOrCreate: true);

  Future<void> updateGoal(Map<String, dynamic> value) => updateDocumentListValue(
      collection: _goalsCollection, docId: userId, fieldKey: AppConstants.goals, update: value);
  Future<bool> uploadNewGoal(Map<String, dynamic> value, {String? goalUserId}) =>
      appendValueToDocumentList(
          collection: _goalsCollection,
          docId: goalUserId ?? userId,
          fieldKey: AppConstants.goals,
          update: value);

  Future<void> updateUserEvalsList({required Map<String, dynamic> eval, required String userId}) =>
      updateDocumentListValue(
          collection: _usersCollection,
          docId: userId,
          fieldKey: AppConstants.evals,
          update: eval,
          customMatchKey: AppConstants.author);

  Future<void> addUserDeletedProgramList(
          {required Map<String, dynamic> deletedProgram, required String userId}) =>
      updateDocumentListValue(
          collection: _usersCollection,
          docId: userId,
          fieldKey: AppConstants.deletedProgram,
          update: deletedProgram);

  Future<bool?> deleteUserDeletedProgramList({required String programId, required String userId}) =>
      deleteDocumentListValue(
          collection: _usersCollection,
          docId: userId,
          fieldKey: AppConstants.deletedProgram,
          valueId: programId);

  Future<DocumentSnapshot> downloadCurrentUserInfo() =>
      getDocumentSnapshot(collection: _usersCollection, document: userId);
  Stream<DocumentSnapshot> getUserInfoStream({required String userId}) =>
      getDocumentStream(collection: _usersCollection, document: userId);
  Future<DocumentSnapshot> downloadUserInfo({required String userId}) =>
      getDocumentSnapshot(collection: _usersCollection, document: userId);
  Future<DocumentSnapshot> downloadUserCredentials({required String userId}) =>
      getDocumentSnapshot(collection: _credentialsCollection, document: userId);

  Future<DocumentSnapshot> downloadUserGoals({required String userId}) =>
      getDocumentSnapshot(collection: _goalsCollection, document: userId);
  Stream<DocumentSnapshot> getUserGoalsStream({required String userId}) =>
      getDocumentStream(collection: _goalsCollection, document: userId);
  // query Methods
  // Upcoming
  Query getSeshes(Query Function(CollectionReference collection)? queryFilter) =>
      getCollectionQuery(collection: _seshCollection, queryFilter: queryFilter);
  Query getPrograms(Query Function(CollectionReference collection)? queryFilter) =>
      getCollectionQuery(collection: _programCollection, queryFilter: queryFilter);
  Query getUpcomingFaves({Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
          collection: _usersCollection,
          id: userId,
          subCollection: _userFavesCollection,
          queryFilter: queryFilter);

  // user believer Motivator
  Query getProfilebelievers({Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
          collection: _usersCollection,
          id: userId,
          subCollection: _userbelieversCollection,
          queryFilter: queryFilter);
  Query getProfilebelieving({Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
          collection: _usersCollection,
          id: userId,
          subCollection: _userbelievingCollection,
          queryFilter: queryFilter);
  Query getProfileMotivators({Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
          collection: _usersCollection,
          id: userId,
          subCollection: _userMotivatorsCollection,
          queryFilter: queryFilter);
  Query getProfileMotivating({Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
          collection: _usersCollection,
          id: userId,
          subCollection: _userMotivatingCollection,
          queryFilter: queryFilter);

  // Pchat
  Query getCurrentUserPchatQuery(Query Function(CollectionReference collection)? queryFilter) =>
      getCollectionQuery(
          collection: _pchatCollection,
          id: userId,
          subCollection: _pchatCollection,
          queryFilter: (collection) => (queryFilter?.call(collection) ?? collection)
              .orderBy(AppConstants.hasUnreadMessages, descending: true));

  // user village Query
  Query getVillageHut({Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
          collection: _villagePostsCollection,
          id: userId,
          subCollection: _villagePostsSubCollection,
          queryFilter: queryFilter);
  Query getVillageFeed({Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
          collection: _villagePostsCollection,
          id: userId,
          subCollection: _villageCollection,
          queryFilter: queryFilter);
  // response query
  Query getResponsesQuery(
          {required String objectUserId,
          required String objectId,
          required VillageReplyType type,
          Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
          collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
          id: objectUserId,
          subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
          subDocumentId: objectId,
          subSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
          queryFilter: queryFilter);
  Query getResponsesToResponsesQuery(
          {required String objectUserId,
          required String objectId,
          required String responseId,
          required VillageReplyType type,
          Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
          collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
          id: objectUserId,
          subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
          subDocumentId: objectId,
          subSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
          subSubDocumentId: responseId,
          thirdSubCollection:
              _collectionFromVillageReplyType(type, VillageReplyLevel.responsesToResponses),
          queryFilter: queryFilter);

  Query getChatMessagesQuery(
          {required bool isSeshProgram,
          required String chatId,
          Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
          collection: isSeshProgram ? _seshProgramChatsCollection : _chatsCollection,
          id: chatId,
          subCollection: _messagesSubCollection,
          queryFilter: (collection) => (queryFilter?.call(collection) ?? collection)
              .orderBy(AppConstants.utcDateTime, descending: true));

  Future<int> getUnreadMessagesCount(
          {required bool isSeshProgram,
          required String chatId,
          required DateTime lastOpened,
          Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionDocumentCount(
          collection: isSeshProgram ? _seshProgramChatsCollection : _chatsCollection,
          id: chatId,
          subCollection: _messagesSubCollection,
          queryFilter: (collection) => (queryFilter?.call(collection) ?? collection)
              .where(AppConstants.utcDateTime, isGreaterThan: lastOpened.toUtc()));

  Future<int> getStarredMessagesCount(
          {required bool isSeshProgram,
          required String chatId,
          Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionDocumentCount(
          collection: isSeshProgram ? _seshProgramChatsCollection : _chatsCollection,
          id: chatId,
          subCollection: _messagesSubCollection,
          queryFilter: (collection) => (queryFilter?.call(collection) ?? collection)
              .where(AppConstants.starredMemberId, arrayContains: userId));

  Future<int> get getProfilebelieverCount => getCollectionDocumentCount(
      collection: _usersCollection, id: userId, subCollection: _userbelieversCollection);

  //*************** Post Methods ***************

  // Download
  Stream<DocumentSnapshot> getVillagePostStream({required String postId}) =>
      getSubCollectionDocumentStream(
          collection: _villagePostsCollection,
          subCollection: _villagePostsSubCollection,
          id: postId);
  Future<DocumentSnapshot> getVillagePost({required String postId}) =>
      getSubCollectionDocumentSnapshot(
          collection: _villagePostsCollection,
          subCollection: _villagePostsSubCollection,
          id: postId);

  // Upload
  Future<void> uploadNewVillagePost(
          {required Map<String, dynamic> value, Function(String)? onDone}) =>
      uploadNewSubCollectionDocument(
          collection: _villagePostsCollection,
          document: userId,
          subCollection: _villagePostsSubCollection,
          value: value,
          onDone: onDone);
  Future<void> uploadNewVillagePostLike({required String postId}) => appendValueToSubCollectionList(
      collection: _villagePostsCollection,
      subCollection: _villagePostsSubCollection,
      pathId: postId,
      fieldKey: AppConstants.likes,
      value: userId);
  Future<void> uploadNewVillagePostShare(
          {required String postId,
          required Map<String, dynamic> content,
          required Map<String, dynamic> postContent,
          required Function(String) onDone}) =>
      appendValueToSubCollectionList(
          collection: _villagePostsCollection,
          subCollection: _villagePostsSubCollection,
          pathId: postId,
          fieldKey: AppConstants.shares,
          value: content,
          onDone: (String bcastId) {
            postContent[AppConstants.shareId] = bcastId;
            uploadNewVillagePost(value: postContent, onDone: onDone);
          });

  // Update
  Future<void> removeVillagePostLike({required String postId}) => updateSubCollectionListValue(
      collection: _villagePostsCollection,
      subCollection: _villagePostsSubCollection,
      pathId: postId,
      fieldKey: AppConstants.likes,
      update: userId,
      delete: true,
      rawMatch: true);
  Future<void> sharePost({required String postId}) => appendValueToSubCollectionList(
      collection: _villagePostsCollection,
      subCollection: _villagePostsSubCollection,
      pathId: postId,
      fieldKey: AppConstants.shares,
      value: userId);
  void updateVillagePost({required String postId, required Map<String, dynamic> update}) =>
      updateSubCollectionDocument(
          collection: _villagePostsCollection,
          documentId: userId,
          subCollection: _villagePostsSubCollection,
          subDocumentId: postId,
          update: update);
  void setVillagePostStarred(String postId, {bool isStarred = true}) => updateSubCollectionDocument(
      collection: _villagePostsCollection,
      documentId: userId,
      subCollection: _villageCollection,
      subDocumentId: postId,
      update: {AppConstants.id: postId, AppConstants.isStarred: isStarred});

  // Delete
  Future<void> deleteVillagePost(
      {required String postId, String? originalPostId, String? shareId}) async {
    String id = postId;
    if (!postId.contains(AppConstants.databaseAddressDelimeter)) {
      id = '$userId${AppConstants.databaseAddressDelimeter}$postId';
    }
    await deleteSubDocument(
        collection: _villagePostsCollection, subCollection: _villagePostsCollection, pathId: id);
    if (originalPostId != null && shareId != null) {
      DocumentReference postDoc = getSubDocument(
          collection: _villagePostsCollection,
          subCollection: _villagePostsCollection,
          pathId: originalPostId);
      postDoc.get().then((value) async {
        if (value.data() != null) {
          Map<String, dynamic> postData = value.data() as Map<String, dynamic>;
          postData[AppConstants.shares].removeWhere((e) => e[AppConstants.id] == shareId);
          updateVillagePost(postId: originalPostId, update: postData);
        }
      });
    }
  }

  Future<void> vanishVillagePost({required String postId}) => deleteSubDocument(
      collection: _villagePostsCollection,
      subCollection: _villageCollection,
      idBreakdown: false,
      documentId: userId,
      subDocumentId: postId);

  //*************** VillageReply Methods ***************
  String _collectionFromVillageReplyType(VillageReplyType type, VillageReplyLevel level) {
    switch (type) {
      case VillageReplyType.video:
        switch (level) {
          case VillageReplyLevel.topLevel:
            return _profileVideosCollection;
          case VillageReplyLevel.subCollection:
            return _profileVideosSubCollection;
          case VillageReplyLevel.responses:
            return _profileVideoResponsesSubCollection;
          case VillageReplyLevel.responsesToResponses:
            return _profileVideoResponsesToResponsesSubCollection;
        }
      case VillageReplyType.study:
        switch (level) {
          case VillageReplyLevel.topLevel:
            return _studyCollection;
          case VillageReplyLevel.subCollection:
            return _studySubCollection;
          case VillageReplyLevel.responses:
            return _studyResponsesSubCollection;
          case VillageReplyLevel.responsesToResponses:
            return _studyResponsesToResponsesSubCollection;
        }
      case VillageReplyType.post:
        switch (level) {
          case VillageReplyLevel.topLevel:
            return _villagePostsCollection;
          case VillageReplyLevel.subCollection:
            return _villagePostsSubCollection;
          case VillageReplyLevel.responses:
            return _villagePostsResponsesSubCollection;
          case VillageReplyLevel.responsesToResponses:
            return _villagePostsResponsesToResponsesSubCollection;
        }
    }
  }

  // Download
  Future<int> getResponseCount(
          {required String objectUserId,
          required String objectId,
          required VillageReplyType type,
          Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionDocumentCount(
          collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
          id: objectUserId,
          subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
          subDocumentId: objectId,
          subSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
          queryFilter: queryFilter);
  Future<int> getResponsesToResponsesCount(
          {required String objectUserId,
          required String objectId,
          required String responseId,
          required VillageReplyType type,
          Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionDocumentCount(
          collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
          id: objectUserId,
          subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
          subDocumentId: objectId,
          subSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
          subSubDocumentId: responseId,
          thirdSubCollection:
              _collectionFromVillageReplyType(type, VillageReplyLevel.responsesToResponses),
          queryFilter: queryFilter);
  Stream<QuerySnapshot> downloadResponses(
          {required String objectUserId,
          required String objectId,
          required VillageReplyType type,
          Query Function(CollectionReference collection)? queryFilter}) =>
      getResponsesQuery(
              objectId: objectId, objectUserId: objectUserId, type: type, queryFilter: queryFilter)
          .snapshots();

  Stream<QuerySnapshot> downloadResponsesToResponsesStream(
          {required String objectUserId,
          required String objectId,
          required String responseId,
          required VillageReplyType type}) =>
      getSubCollection(
        method: DownloadMethod.stream,
        collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
        docId: objectUserId,
        subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
        subDocId: objectId,
        secondSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
        secondSubDocId: responseId,
        thirdSubCollection:
            _collectionFromVillageReplyType(type, VillageReplyLevel.responsesToResponses),
      );

  // Upload
  Future<void> uploadResponse(
          {required String objectUserId,
          required String objectId,
          required Map<String, dynamic> responseMap,
          required VillageReplyType type,
          Function(String)? onDone}) =>
      uploadNewSubCollectionDocument(
          collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
          document: objectUserId,
          subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
          subDocument: objectId,
          secondSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
          value: responseMap,
          onDone: (docId) => onDone != null ? onDone(docId) : null);
  Future<void> uploadResponseToResponse(
      {required String objectUserId,
      required String objectId,
      required String responseId,
      required Map<String, dynamic> responseToResponseMap,
      required VillageReplyType type,
      Function(String)? onDone}) async {
    await uploadNewSubCollectionDocument(
        collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
        document: objectUserId,
        subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
        subDocument: objectId,
        secondSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
        secondSubDocId: responseId,
        thirdSubCollection:
            _collectionFromVillageReplyType(type, VillageReplyLevel.responsesToResponses),
        value: responseToResponseMap,
        onDone: onDone);
    _alterResponseNumReplies(
        objectUserId: objectUserId, objectId: objectId, responseId: responseId, type: type);
  }

  // Update
  Future<void> updateResponse(
          {required String objectUserId,
          required String objectId,
          required Map<String, dynamic> update,
          required VillageReplyType type}) =>
      updateSubCollectionDocument(
          collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
          documentId: objectUserId,
          subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
          subDocumentId: objectId,
          secondSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
          secondSubDocumentId: update[AppConstants.id],
          update: update);
  Future<void> updateResponseToResponse(
          {required String objectUserId,
          required String objectId,
          required String responseId,
          required Map<String, dynamic> update,
          required VillageReplyType type}) =>
      updateSubCollectionDocument(
          collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
          documentId: objectUserId,
          subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
          subDocumentId: objectId,
          secondSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
          secondSubDocumentId: responseId,
          thirdSubCollection:
              _collectionFromVillageReplyType(type, VillageReplyLevel.responsesToResponses),
          thirdSubDocumentId: update[AppConstants.id],
          update: update);
  // Delete
  Future<void> deleteResponse(
          {required String objectUserId,
          required String objectId,
          required String responseId,
          required VillageReplyType type}) =>
      deleteSubDocument(
          collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
          documentId: objectUserId,
          subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
          subDocumentId: objectId,
          secondSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
          secondSubDocumentId: responseId,
          idBreakdown: false);
  void deleteResponseToResponse(
      {required String objectUserId,
      required String objectId,
      required String responseId,
      required String responseToResponseId,
      required VillageReplyType type}) {
    deleteSubDocument(
        collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
        documentId: objectUserId,
        subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
        subDocumentId: objectId,
        secondSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
        secondSubDocumentId: responseId,
        thirdSubCollection:
            _collectionFromVillageReplyType(type, VillageReplyLevel.responsesToResponses),
        thirdSubDocumentId: responseToResponseId,
        idBreakdown: false);
    _alterResponseNumReplies(
        objectUserId: objectUserId,
        objectId: objectId,
        responseId: responseId,
        type: type,
        subtract: true);
  }

  void _alterResponseNumReplies(
      {required String objectUserId,
      required String objectId,
      required String responseId,
      required VillageReplyType type,
      bool subtract = false}) {
    getSubCollectionDocumentSnapshot(
            collection: _collectionFromVillageReplyType(type, VillageReplyLevel.topLevel),
            id: objectUserId,
            subCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.subCollection),
            subDocumentId: objectId,
            secondSubCollection: _collectionFromVillageReplyType(type, VillageReplyLevel.responses),
            secondSubDocId: responseId,
            idBreakdown: false)
        .then((snapshot) {
      var rawData = snapshot.data();
      Map<String, dynamic> rawMap = {};
      if (rawData != null) rawMap = rawData as Map<String, dynamic>;
      rawMap[AppConstants.id] = responseId;
      if (subtract) {
        rawMap[AppConstants.numReplies]--;
      } else {
        rawMap[AppConstants.numReplies]++;
      }
      updateResponse(objectUserId: objectUserId, objectId: objectId, update: rawMap, type: type);
    });
  }

  //*************** Study Methods ***************
  // Download

  /// Takes a map of form {author: [list of study ids]}.
  ///   Returns a map of form {studyId: studyMap}
  Future<Map<String, Map<String, dynamic>>> downloadListOfStudys(
      {required Map<String, List<String>> studyIds}) async {
    // Since studys are separated by userId, we must use a map with userId as key and studyIds as value
    Map<String, Map<String, dynamic>> finalMap = {};
    for (MapEntry<String, List<String>> map in studyIds.entries) {
      await getListOfSubCollectionDocuments(
              collection: _studyCollection,
              docId: map.key,
              subCollection: _studySubCollection,
              subDocumentIds: map.value)
          .then((Map<String, Map<String, dynamic>> value) {
        finalMap.addAll(value);
      });
    }
    return finalMap;
  }

  Future<DocumentSnapshot> downloadStudy({required String studyId, required String studyUserId}) =>
      getSubCollectionDocumentSnapshot(
          collection: _studyCollection,
          id: studyUserId,
          subCollection: _studySubCollection,
          subDocumentId: studyId,
          idBreakdown: false);

  Stream<DocumentSnapshot> downloadStudyStream(
          {required String studyId, required String studyUserId}) =>
      getSubCollectionDocumentStream(
          collection: _studyCollection,
          id: studyUserId,
          subCollection: _studySubCollection,
          subDocumentId: studyId,
          idBreakdown: false);
  dynamic downloadUserStudys({required String userId, required DownloadMethod method}) =>
      getSubCollection(
          method: method,
          collection: _studyCollection,
          docId: userId,
          subCollection: _studySubCollection);
  // Upload
  Future<void> uploadNewStudyPost(Map<String, dynamic> value) => uploadNewSubCollectionDocument(
      collection: _studyCollection,
      document: userId,
      subCollection: _studySubCollection,
      subDocument: value[AppConstants.id],
      value: value);
  // Update
  Future<void> updateStudyPost(
          {required String studyUserId, required Map<String, dynamic> update}) =>
      updateSubCollectionDocument(
          collection: _studyCollection,
          documentId: studyUserId,
          subCollection: _studySubCollection,
          subDocumentId: update[AppConstants.id],
          update: update);

  // Delete
  Future<void> deleteStudyPost(String studyId) async {
    await deleteSubDocument(
        collection: _studyCollection,
        documentId: userId,
        subCollection: _studySubCollection,
        subDocumentId: studyId,
        idBreakdown: false);
    await downloadUserPrograms().then((snapshot) async {
      DatabaseCleaningMethods.purifyDatabaseQuerySnapshot(snapshot)
          .forEach((key, programMap) async {
        programMap[AppConstants.linkedStudyPosts].remove(studyId);
        await updateProgram(key, programMap);
      });
    });
  }

  //*************** ProfileVideo Methods ***************
  // Download
  Future<Map<String, Map<String, dynamic>>> downloadListOfVideos(
      {required Map<String, List<String>> videoIds}) async {
    // Since videos are separated by userId, we must use a map with userId as key and videoIds as value
    Map<String, Map<String, dynamic>> finalMap = {};
    for (MapEntry<String, List<String>> map in videoIds.entries) {
      await getListOfSubCollectionDocuments(
              collection: _profileVideosCollection,
              docId: map.key,
              subCollection: _profileVideosSubCollection,
              subDocumentIds: map.value)
          .then((Map<String, Map<String, dynamic>> value) {
        finalMap.addAll(value);
      });
    }
    return finalMap;
  }

  Future<DocumentSnapshot> downloadVideo({required String videoId, required String videoUserId}) =>
      getSubCollectionDocumentSnapshot(
          collection: _profileVideosCollection,
          id: videoUserId,
          subCollection: _profileVideosSubCollection,
          subDocumentId: videoId,
          idBreakdown: false);

  Stream<DocumentSnapshot> downloadVideoStream(
          {required String videoId, required String videoUserId}) =>
      getSubCollectionDocumentStream(
          collection: _profileVideosCollection,
          id: videoUserId,
          subCollection: _profileVideosSubCollection,
          subDocumentId: videoId,
          idBreakdown: false);
  dynamic downloadUserProfileVideos({required String userId, required DownloadMethod method}) =>
      getSubCollection(
          method: method,
          collection: _profileVideosCollection,
          docId: userId,
          subCollection: _profileVideosSubCollection);
  // Upload
  Future<void> uploadUserProfileVideos(Map<String, dynamic> value) =>
      uploadNewSubCollectionDocument(
          collection: _profileVideosCollection,
          document: userId,
          subCollection: _profileVideosSubCollection,
          subDocument: value[AppConstants.id],
          value: value);
  // Update
  Future<void> updateUserProfileVideo(
          {required String videoUserId, required Map<String, dynamic> update}) =>
      updateSubCollectionDocument(
          collection: _profileVideosCollection,
          documentId: videoUserId,
          subCollection: _profileVideosSubCollection,
          subDocumentId: update[AppConstants.id],
          update: update);
  // Delete
  Future<void> deleteVideo(String videoId) async {
    await deleteSubDocument(
        collection: _profileVideosCollection,
        documentId: userId,
        subCollection: _profileVideosSubCollection,
        subDocumentId: videoId,
        idBreakdown: false);
    await downloadUserPrograms().then((snapshot) async {
      DatabaseCleaningMethods.purifyDatabaseQuerySnapshot(snapshot)
          .forEach((key, programMap) async {
        programMap[AppConstants.linkedVideos].remove(videoId);
        await updateProgram(key, programMap);
      });
    });
  }

  //*************** SeshProgram Methods ***************
  // Upload
  Future<SeshSession> uploadNewSesh(
      Map<String, dynamic> value, String creatorFirstName, Position? creatorPosition, String title) async {
    String chatIdV = '';
    String seshId = '';
    value[AppConstants.participantIds] = [userId];
    await uploadNewCollectionDocument(
        collection: _seshCollection,
        value: value,
        onDone: (docId) async {
          Map<String, dynamic> newValue = value;
          newValue[AppConstants.id] = docId;
          seshId = docId;
          await appendValueToDocumentList(
              collection: _usersCollection,
              docId: userId,
              fieldKey: AppConstants.seshes,
              update: docId,
              assignId: false);
          await appendValueToDocumentList(
              collection: _usersCollection,
              docId: userId,
              fieldKey: AppConstants.joinedSeshes,
              update: docId,
              assignId: false);
          await _createSeshProgramChat(
              creatorPosition: creatorPosition,
              seshProgramId: docId,
              isGroup: true,
              isSesh: true,
              onDone: (String chatId) {
                newValue[AppConstants.chatId] = chatId;
                chatIdV = chatId;
              });

          await addParticipantToSesh(
              invitationSender: '',
              sesh: newValue,
              participantAsMap: Participant(userId: userId).toMap(),
              participantFirstName: creatorFirstName,
              isAuthor: true);
          await uploadSeshProgramChatMessage(
            chatId: chatIdV,
            onDone: (docId) {},
            message: ChatMessage(
                    content: "${AppLanguage.sesh} created by $creatorFirstName",
                    isInformationLine: true,
                    author: "",
                    datetime: TimeStamp.now())
                .toMap());
        });

    final chatSession = SeshSession(
      chatId: chatIdV,
      seshId: seshId,
    );
    return chatSession;
  }

  Future<bool> isTitleAlreadyUsed(String title) async {
    final seshQuery = await FirebaseFirestore.instance
        .collection(_seshCollection)
        .where(AppConstants.virtualShortenedLink, isEqualTo: title)
        .get();
    final programQuery = await FirebaseFirestore.instance
        .collection(_programCollection)
        .where(AppConstants.virtualShortenedLink, isEqualTo: title)
        .get();

    return seshQuery.docs.isNotEmpty || programQuery.docs.isNotEmpty;
  }

  Future<List<CallLog>> getCallLogs(String userId, bool isCaller) async {
    final firestore = FirebaseFirestore.instance;

    final callLogsQuery = firestore
        .collection(_callLogsCollection)
        .where(isCaller ? AppConstants.callerId : AppConstants.receiverId, isEqualTo: userId)
        .get();

    final results = await Future.wait([callLogsQuery]);

    final callLogsData = results
        .expand((querySnapshot) => querySnapshot.docs.map((doc) => doc.data()).toList())
        .toList();
    List<CallLog> callLogs = [];
    callLogs = callLogsData.map((data) => CallLog.fromMap(data)).toList();

    try {
      callLogs = callLogsData.map((data) => CallLog.fromMap(data)).toList();
    } catch (e) {
      debugPrint(e.toString());
    }

    // sort the call logs
    callLogs.sort((a, b) {
      final aTime = a.callCreateTime;
      final bTime = b.callCreateTime;
      return bTime.compareTo(aTime);
    });

    return callLogs;
  }

  Future<Map<String, dynamic>> uploadNewProgram(
      Program value, String creatorFirstName, Position? creatorPosition) async {
    // Initialize participantIds list with author as only one
    value.participantIds = [userId];
    String docId = value.id!;
    // Add programId to the program Goal
    if (value.goal != null) {
      value.goal!.programId = docId;
    }
    // Upload new program
    await uploadDocument(collection: _programCollection, content: value.toMap(), docId: docId);
    // Add program to user's created programs
    await appendValueToDocumentList(
        collection: _usersCollection,
        docId: userId,
        fieldKey: AppConstants.programs,
        update: docId,
        assignId: false);
    // Add program to user's joined programs
    await appendValueToDocumentList(
        collection: _usersCollection,
        docId: userId,
        fieldKey: AppConstants.joinedPrograms,
        update: docId,
        assignId: false);
    // Create program chat and add Id to program
    await _createSeshProgramChat(
        creatorPosition: creatorPosition,
        seshProgramId: docId,
        isGroup: true,
        isSesh: false,
        onDone: (String chatId) => value.chatId = chatId);
    // Start program poll and add to program nextPollId
    await startNewProgramPoll(onDone: (String pollId) async {
      await updateDocumentField(
          collection: _programCollection, docId: docId, update: {AppConstants.nextPollId: pollId});
    });
    // Add author as participant in program
    await addParticipantToProgram(
        program: value,
        participant: Participant(userId: userId),
        participantFirstName: creatorFirstName,
        isAuthor: true,
        addGoalsToParticipant: false,
        incrementProgramsJoinedCount: false,
        userInfo: UserInfo());
    // upload first message
    await uploadSeshProgramChatMessage(
        chatId: value.chatId!,
        onDone: (docId) {},
        message: ChatMessage(
                content: "${AppLanguage.program} created by $creatorFirstName",
                isInformationLine: true,
                author: "",
                datetime: TimeStamp.now())
            .toMap());
    // Return program object as map
    return value.toMap();
  }

  Future<bool> addParticipantToSesh(
      {required Map<String, dynamic> sesh,
      required Map<String, dynamic> participantAsMap,
      required String participantFirstName,
      required String invitationSender,
      bool isAuthor = false}) async {
    if (!sesh[AppConstants.participantIds].contains(participantAsMap[AppConstants.userId])) {
      sesh[AppConstants.participantIds].add(participantAsMap[AppConstants.userId]);
    }

    await updateSesh(sesh[AppConstants.id], sesh);

    String invitationSenderFirstName = '';
    if (invitationSender != "") {
      final participant = await downloadUserInfo(userId: invitationSender);
      final UserInfo participantInfo = UserInfo.fromSnapshot(participant);
      invitationSenderFirstName = participantInfo.firstName;
    }
    await uploadNewSubCollectionDocument(
        collection: _seshCollection,
        document: sesh[AppConstants.id],
        subCollection: _chatParticipantsSubCollection,
        subDocument: participantAsMap[AppConstants.userId],
        value: participantAsMap,
        onDone: (String newParticipantId) async {
          await addMemberToSeshProgramChat(
              chatId: sesh[AppConstants.chatId],
              memberUserId: participantAsMap[AppConstants.userId],
              chatMember: {
                AppConstants.userId: participantAsMap[AppConstants.userId],
                AppConstants.chatId: sesh[AppConstants.chatId],
                AppConstants.basedInPosition: participantAsMap[AppConstants.basedInPosition],
                AppConstants.notAcceptingbelievers:
                    participantAsMap[AppConstants.notAcceptingbelievers],
                AppConstants.isActive: true,
                AppConstants.isSpecialGuest: false,
                AppConstants.dateJoinedChat: DateTime.now().toUtc()
              });
          if (!isAuthor) {
            uploadSeshProgramChatMessage(
                chatId: sesh[AppConstants.chatId],
                onDone: (docId) {},
                message: ChatMessage(
                        content: invitationSenderFirstName == ""
                            ? "$participantFirstName has just joined"
                            : "$participantFirstName joined via $invitationSenderFirstName's invite",
                        isInformationLine: true,
                        author: "",
                        datetime: TimeStamp.now())
                    .toMap());
            await appendValueToDocumentList(
                collection: _usersCollection,
                docId: userId,
                fieldKey: AppConstants.joinedSeshes,
                update: sesh[AppConstants.id],
                assignId: false);
          }
        });
    return true;
  }

  Future<void> addParticipantToProgram({
    required Program program,
    required Participant participant,
    required String participantFirstName,
    required bool addGoalsToParticipant,
    required UserInfo userInfo,
    required bool incrementProgramsJoinedCount,
    String? invitationSender,
    bool isAuthor = false,
  }) async {
    final authorInfoSnapshot = await downloadUserInfo(userId: program.author);
    final UserInfo authorInfo = UserInfo.fromSnapshot(authorInfoSnapshot);
    final nowTimestamp = TimeStamp.now();
    final oneSec = Duration(seconds: 1);

    String invitationSenderFirstName = '';
    if (invitationSender != null && invitationSender != "") {
      final participant = await downloadUserInfo(userId: invitationSender);
      final UserInfo participantInfo = UserInfo.fromSnapshot(participant);
      invitationSenderFirstName = participantInfo.firstName;
    }
    // Add participant to participant sub-collection

    final participantMap = participant.toMap();
    participantMap[AppConstants.userId] = ''; // Will be corrected few lines down

    await uploadNewSubCollectionDocument(
      collection: _programCollection,
      document: program.id!,
      subCollection: _chatParticipantsSubCollection,
      subDocument: participant.userId,
      value: participantMap,
      onDone: (String newParticipantId) async {
        // Add to program chat
        await addMemberToSeshProgramChat(
            chatId: program.chatId!,
            memberUserId: participant.userId,
            chatMember: {
              AppConstants.userId: participant.userId,
              AppConstants.chatId: program.chatId!,
              AppConstants.basedInPosition: participant.basedInPosition,
              AppConstants.isActive: true,
              AppConstants.isSpecialGuest: participant.isSpecialGuest,
              AppConstants.dateJoinedChat: DateTime.now().toUtc(),
            });
        if (!isAuthor) {
          // Add new notification message to program chat
          if (program.welcomeMessage != null && program.welcomeMessage!.isNotEmpty) {
            await uploadSeshProgramChatMessage(
                chatId: program.chatId!,
                onDone: (docId) {},
                message: ChatMessage(
                  content: program.welcomeMessage!,
                  author: program.author,
                  datetime: nowTimestamp,
                  name: '${authorInfo.firstName} ${authorInfo.lastName}',
                ).toMap());
          }
          await uploadSeshProgramChatMessage(
              chatId: program.chatId!,
              onDone: (docId) {},
              message: ChatMessage(
                      content: invitationSenderFirstName == ""
                          ? "$participantFirstName has just joined"
                          : participant.isSpecialGuest
                              ? "$participantFirstName joined as a special guest"
                              : "$participantFirstName joined via $invitationSenderFirstName's invite",
                      isInformationLine: true,
                      author: "",
                      datetime: nowTimestamp.add(oneSec))
                  .toMap());
          // // Add ID to participant ID's of program
          program.participantIds.add(participant.userId);
          // If personal program, set the newPersonalClient bool to true
          if (participant.isSpecialGuest) {
            program.specialGuest = participant.userId;
            program.invitedSpecialGuest = null;
          }
          if (!program.isGroup! && !participant.isSpecialGuest) {
            program.personalProgramStage = PersonalProgramStage.newClient;
          }
          await updateProgram(program.id!, program.toMap());
          // Add program to participants joinedPrograms
          await appendValueToDocumentList(
              collection: _usersCollection,
              docId: participant.userId,
              fieldKey: AppConstants.joinedPrograms,
              update: program.id,
              assignId: false);
          if (incrementProgramsJoinedCount) {
            await incrementUserProgramsJoinedCount(userInfo: userInfo);
          }
          if (addGoalsToParticipant && program.isGroup! && program.goal != null) {
            // Delete any deleted goals for this program in case the user is re-entering the program
            // deleteDeletedGoal(goalUserId: participantAsMap[AppConstants.userId], programId: program[AppConstants.id]);
            // If group program, add new goal with reference to program goal for participant to their profile
            Goal programGoalReference =
                Goal(programId: program.id, programJoinedDate: nowTimestamp);
            uploadNewGoal(
              programGoalReference.toMap(),
              goalUserId: participant.userId,
            );
          }
        }
        // touch participant again to make the real time update via stream builder
        await updateDocumentField(
            collection: '$_programCollection/${program.id}/$_chatParticipantsSubCollection',
            docId: participant.userId, // Corrected here
            update: {AppConstants.userId: participant.userId});
      },
    );
  }

  Future<void> removeParticipantFromSesh(
      {required String seshId, required String userToRemoveId, required String seshChatId}) async {
    await deleteDocumentListValue(
        collection: _seshCollection,
        docId: seshId,
        fieldKey: AppConstants.participantIds,
        valueId: userToRemoveId,
        rawMatch: true);
    await deleteSubDocument(
        collection: _seshCollection,
        documentId: seshId,
        subCollection: _chatParticipantsSubCollection,
        subDocumentId: userToRemoveId,
        idBreakdown: false);
    await deleteDocumentListValue(
        collection: _usersCollection,
        docId: userId,
        fieldKey: AppConstants.joinedSeshes,
        valueId: seshId,
        rawMatch: true);
    await removeMemberFromSeshProgramChat(chatId: seshChatId, userToRemoveId: userToRemoveId);
  }

  Future removeParticipantFromProgram(
      {required Program program,
      required String userToRemoveId,
      required String programChatId}) async {
    String programId = program.id!;
    if (program.specialGuest == userToRemoveId) {
      program.specialGuest = null;
    }
    await deleteDocumentListValue(
        collection: _programCollection,
        docId: programId,
        fieldKey: AppConstants.participantIds,
        valueId: userToRemoveId,
        rawMatch: true);
    program.participantIds.remove(userToRemoveId);
    await removeMemberFromSeshProgramChat(chatId: programChatId, userToRemoveId: userToRemoveId);
    await deleteSubDocument(
        collection: _programCollection,
        documentId: programId,
        subCollection: _chatParticipantsSubCollection,
        subDocumentId: userToRemoveId,
        idBreakdown: false);
    await deleteDocumentListValue(
        collection: _usersCollection,
        docId: userId,
        fieldKey: AppConstants.joinedPrograms,
        valueId: programId,
        rawMatch: true);
    await removeMemberFromSeshProgramChat(chatId: programChatId, userToRemoveId: userToRemoveId);
    if (!program.isGroup!) {
      if (program.personalProgramStage == PersonalProgramStage.planSentToClient &&
          program.personalPlanNotifId != null) {
        await declinePlan(userId: userToRemoveId, notificationId: program.personalPlanNotifId!);
      }
      program.resetPersonalProgram();
    }
    if (program.isGroup! && program.userUnderFirstExperience(userToRemoveId)) {
      program.firstExperienceList?.endGroupFE(userToRemoveId);
    }
    await updateProgram(programId, program.toMap());
  }

  Future declinePlan({required String userId, required String notificationId}) async {
    // cannot use updateSubDocumentField because it will not work with a pathId that contains a "-"
    // updateSubDocumentField(collection: _notificationsCollection, subCollection: _notificationsSubCollection, pathId: path, update: {AppConstants.acceptDeclineStatus: NotificationAcceptDeclineStatus.declined.name});

    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final document = firestore
        .collection(_notificationsCollection)
        .doc(userId)
        .collection(_notificationsSubCollection)
        .doc(notificationId);

    await document
        .update({
          AppConstants.acceptDeclineStatus: NotificationAcceptDeclineStatus.declined.name,
          AppConstants.isResolved: true,
        })
        .then((value) => debugPrint("Field successfully updated"))
        .catchError((error) => debugPrint("Failed to update field"));
  }

  downloadSeshParticipantsStream({required String seshId}) => getSubCollection(
      method: DownloadMethod.stream,
      collection: _seshCollection,
      docId: seshId,
      subCollection: _chatParticipantsSubCollection);

  downloadProgramParticipantsStream({required String programId}) => getSubCollection(
      method: DownloadMethod.stream,
      collection: _programCollection,
      docId: programId,
      subCollection: _chatParticipantsSubCollection);

  Future downloadProgramParticipantsFuture({required String programId}) => getSubCollection(
      method: DownloadMethod.future,
      collection: _programCollection,
      docId: programId,
      subCollection: _chatParticipantsSubCollection);

  downloadProgramParticipant({required String programId, required String participantId}) =>
      getSubCollectionDocumentSnapshot(
          collection: _programCollection,
          id: programId,
          subCollection: _chatParticipantsSubCollection,
          subDocumentId: participantId,
          idBreakdown: false);

  updateSeshParticipant({required String seshId, required Map<String, dynamic> participantMap}) =>
      updateSubCollectionDocument(
          collection: _seshCollection,
          documentId: seshId,
          subCollection: _chatParticipantsSubCollection,
          subDocumentId: participantMap[AppConstants.userId],
          update: participantMap);

  updateProgramParticipant(
          {required String programId, required Map<String, dynamic> participantMap}) =>
      updateSubCollectionDocument(
          collection: _programCollection,
          documentId: programId,
          subCollection: _chatParticipantsSubCollection,
          subDocumentId: participantMap[AppConstants.userId],
          update: participantMap);

  Future updateSesh(String seshId, Map<String, dynamic> value, {Sesh? oldSesh}) async {
    await updateDocumentField(collection: _seshCollection, docId: seshId, update: value);
    bool isActiveSesh = value[AppConstants.participantIds].length > 1;
    if (oldSesh != null && isActiveSesh) {
      oldSesh.compare(value).forEach((element) async {
        await uploadSeshProgramChatMessage(
            chatId: value[AppConstants.chatId],
            onDone: (docId) {},
            message: ChatMessage(
                    content: element,
                    isInformationLine: true,
                    author: "",
                    datetime: TimeStamp.now())
                .toMap());
      });
    }
  }

  Future<bool> updateProgram(String programId, Map<String, dynamic> value) async =>
      await updateDocumentField(collection: _programCollection, docId: programId, update: value);

  void deleteSesh(Map<String, dynamic> sesh) {
    if (sesh[AppConstants.id] == null) return;
    for (String id in sesh[AppConstants.participantIds]) {
      deleteSubDocument(
          collection: _seshCollection,
          documentId: sesh[AppConstants.id],
          subCollection: _chatParticipantsSubCollection,
          subDocumentId: id,
          idBreakdown: false);
    }
    deleteDocument(collection: _seshCollection, document: sesh[AppConstants.id]);
    List participantIds = sesh[AppConstants.participantIds];
    deleteDocumentListValue(
        collection: _usersCollection,
        docId: userId,
        fieldKey: AppConstants.seshes,
        valueId: sesh[AppConstants.id]);
    for (String partId in participantIds) {
      if (partId != userId) {
        deleteDocumentListValue(
            collection: _usersCollection,
            docId: partId,
            fieldKey: AppConstants.joinedSeshes,
            valueId: sesh[AppConstants.id],
            rawMatch: true);
      }
    }
    if (sesh[AppConstants.chatId] != null) deleteSeshProgramChat(chatId: sesh[AppConstants.chatId]);
  }

  Future<void> deleteProgram(Map<String, dynamic> program) async {
    for (String id in program[AppConstants.participantIds]) {
      await deleteSubDocument(
          collection: _programCollection,
          documentId: program[AppConstants.id],
          subCollection: _chatParticipantsSubCollection,
          subDocumentId: id,
          idBreakdown: false);
    }
    await deleteDocument(collection: _programCollection, document: program[AppConstants.id]);
    List participantIds = program[AppConstants.participantIds];
    await deleteDocumentListValue(
        collection: _usersCollection,
        docId: userId,
        fieldKey: AppConstants.programs,
        valueId: program[AppConstants.id],
        rawMatch: true);
    for (String partId in participantIds) {
      if (partId != userId) {
        await deleteDocumentListValue(
            collection: _usersCollection,
            docId: partId,
            fieldKey: AppConstants.joinedPrograms,
            valueId: program[AppConstants.id]);
        if (program[AppConstants.goal] != null) {
          await deleteGoal("", goalUserId: partId, programId: program[AppConstants.id]);
        }
      }
    }
    await Storage.deleteFile(url: program[AppConstants.avatar]);
    if (program[AppConstants.chatId] != null)
      deleteSeshProgramChat(chatId: program[AppConstants.chatId]);
  }

  Future<void> deleteGoal(String goalId, {String? goalUserId, String? programId}) async {
    Map<String, dynamic> goalMap = await getDocumentFromListWithId(
        collection: _goalsCollection,
        fieldKey: AppConstants.goals,
        documentId: programId ?? goalId,
        outerUserId: goalUserId ?? userId,
        userDocDrilldown: true,
        customMatchKey: programId != null ? AppConstants.programId : null);
    goalMap[AppConstants.deletedDate] = DateTime.now();
    await appendValueToDocumentList(
        collection: _goalsCollection,
        docId: goalUserId ?? userId,
        fieldKey: AppConstants.deletedGoals,
        update: goalMap);
    await deleteDocumentListValue(
        collection: _goalsCollection,
        fieldKey: AppConstants.goals,
        valueId: programId ?? goalId,
        docId: goalUserId ?? userId,
        customMatchKey: programId != null ? AppConstants.programId : null);
  }

  Future<void> completeGoal(String goalId, {String? goalUserId, String? programId}) async {
    Map<String, dynamic> goalMap = await getDocumentFromListWithId(
        collection: _goalsCollection,
        fieldKey: AppConstants.goals,
        documentId: programId ?? goalId,
        outerUserId: goalUserId ?? userId,
        userDocDrilldown: true,
        customMatchKey: programId != null ? AppConstants.programId : null);
    await appendValueToDocumentList(
        collection: _goalsCollection,
        docId: goalUserId ?? userId,
        fieldKey: AppConstants.completedGoals,
        update: goalMap);
    await deleteDocumentListValue(
        collection: _goalsCollection,
        fieldKey: AppConstants.goals,
        valueId: programId ?? goalId,
        docId: goalUserId ?? userId,
        customMatchKey: programId != null ? AppConstants.programId : null);
  }

  Stream<DocumentSnapshot> downloadSeshStream(String seshId) =>
      getDocumentStream(collection: _seshCollection, document: seshId);
  Future<DocumentSnapshot> downloadSesh(String seshId) =>
      getDocumentSnapshot(collection: _seshCollection, document: seshId);
  Stream<QuerySnapshot> getUsersSeshesStream({String? seshUserId}) => getSeshes(
          (collection) => collection.where(AppConstants.author, isEqualTo: seshUserId ?? userId))
      .snapshots();

  searchSeshesStream({required Position center, required double radius}) =>
      getGeoQueryDocumentsStream(
          collection: _seshCollection,
          field: AppConstants.location,
          center: center,
          radius: radius);
  searchProgramsStream({required Position center, required double radius}) =>
      getGeoQueryDocumentsStream(
          collection: _programCollection,
          field: AppConstants.location,
          center: center,
          radius: radius);
  Future expelFromSesh(
      {required String seshId,
      required String userToRemoveId,
      required String userToRemoveName,
      required String seshChatId}) async {
    await removeParticipantFromSesh(
        seshId: seshId, userToRemoveId: userToRemoveId, seshChatId: seshChatId);
    await appendValueToDocumentList(
        collection: _seshCollection,
        docId: seshId,
        fieldKey: AppConstants.expelled,
        update: userToRemoveId,
        onDone: (_) async => await uploadSeshProgramChatMessage(
              chatId: seshChatId,
              onDone: (docId) {},
              message: ChatMessage(
                      content: AppLanguage.expelledMessage(userToRemoveName, isSesh: true),
                      isInformationLine: true,
                      author: "",
                      datetime: TimeStamp.now(),
                      ownerAccessOnly: true)
                  .toMap(),
            ));
  }

  Future expelFromProgram(
      {required Program program,
      required String userToRemoveId,
      required String userToRemoveName,
      required String programChatId}) async {
    String programId = program.id!;
    if (program.hasActiveGoal) {
      deleteGoal("", goalUserId: userToRemoveId, programId: programId);
    }
    await removeParticipantFromProgram(
        program: program, userToRemoveId: userToRemoveId, programChatId: programChatId);
    await appendValueToDocumentList(
        collection: _programCollection,
        docId: programId,
        fieldKey: AppConstants.expelled,
        update: userToRemoveId,
        onDone: (_) async => await uploadSeshProgramChatMessage(
              chatId: programChatId,
              onDone: (docId) {},
              message: ChatMessage(
                      content: AppLanguage.expelledMessage(userToRemoveName, isSesh: false),
                      isInformationLine: true,
                      author: "",
                      datetime: TimeStamp.now(),
                      ownerAccessOnly: true)
                  .toMap(),
            ));
  }

  userLeaveSesh(
      {required String seshId,
      required String userToRemoveId,
      required String seshChatId,
      required String firstName}) {
    removeParticipantFromSesh(
        seshId: seshId, userToRemoveId: userToRemoveId, seshChatId: seshChatId);
    uploadSeshProgramChatMessage(
      chatId: seshChatId,
      onDone: (docId) {},
      message: ChatMessage(
              content: "$firstName has left the Sesh",
              isInformationLine: true,
              author: "",
              datetime: TimeStamp.now(),
              ownerAccessOnly: false)
          .toMap(),
    );
  }

  Future userLeaveProgram(
      {required Program program,
      required String userToRemoveId,
      required String programChatId,
      required String firstName}) async {
    String programId = program.id!;
    if (program.hasActiveGoal) {
      await deleteGoal("", goalUserId: userToRemoveId, programId: programId);
    }
    await removeParticipantFromProgram(
        program: program, userToRemoveId: userToRemoveId, programChatId: programChatId);
    await uploadSeshProgramChatMessage(
      chatId: programChatId,
      onDone: (String docId) {},
      message: ChatMessage(
              content: "$firstName has left the program",
              isInformationLine: true,
              author: "",
              datetime: TimeStamp.now(),
              ownerAccessOnly: false)
          .toMap(),
    );
  }

  Future startNewProgramPoll({required Function(String) onDone}) async =>
      await uploadNewCollectionDocument(
        collection: _programPollsCollection,
        value: ProgramPoll().toMap(),
        onDone: (docId) => onDone(docId),
      );
  Future downloadProgramPoll({required String pollId}) async =>
      await getDocumentSnapshot(collection: _programPollsCollection, document: pollId);
  downloadProgramPollStream({required String pollId}) =>
      getDocumentStream(collection: _programPollsCollection, document: pollId);
  downloadListOfProgramPolls(List<String> pollIds) =>
      getListOfDocumentsFromListWithId(collection: _programPollsCollection, documentIds: pollIds);
  Future updateProgramPoll(Map<String, dynamic> poll) async => await updateDocumentField(
      collection: _programPollsCollection, docId: poll[AppConstants.id], update: poll);
  Future uploadProgramPollToChat(
          {required String chatId, required Map<String, dynamic> chatMessage}) =>
      uploadSeshProgramChatMessage(chatId: chatId, message: chatMessage, onDone: (docId) {});

  Future<QuerySnapshot> downloadUserPrograms({String? progUserId}) => getPrograms(
      (collection) => collection.where(AppConstants.author, isEqualTo: progUserId ?? userId)).get();
  Stream<QuerySnapshot> getUsersProgramsStream({String? progUserId}) => getPrograms(
          (collection) => collection.where(AppConstants.author, isEqualTo: progUserId ?? userId))
      .snapshots();
  Future<DocumentSnapshot> downloadProgram(String programId) =>
      getDocumentSnapshot(collection: _programCollection, document: programId);
  Stream<DocumentSnapshot> downloadProgramStream(String programId) =>
      getDocumentStream(collection: _programCollection, document: programId);
  Future addVideoToProgram(
      {required String programId, required String videoId, required chatId}) async {
    await appendValueToDocumentList(
        collection: _programCollection,
        docId: programId,
        fieldKey: AppConstants.linkedVideos,
        update: videoId,
        ignoreDupes: true);
    await uploadSeshProgramChatMessage(
        chatId: chatId,
        onDone: (docId) {},
        message: ChatMessage(
                content: AppLanguage.newVideoWasAdded,
                isInformationLine: true,
                author: "",
                datetime: TimeStamp.now())
            .toMap());
  }

  Future removeVideoFromProgram({required String programId, required String videoId}) async =>
      await deleteDocumentListValue(
          collection: _programCollection,
          docId: programId,
          fieldKey: AppConstants.linkedVideos,
          valueId: videoId,
          rawMatch: true);
  addStudyPostToProgram({required String programId, required String studyId, required chatId}) {
    appendValueToDocumentList(
        collection: _programCollection,
        docId: programId,
        fieldKey: AppConstants.linkedStudyPosts,
        update: studyId,
        ignoreDupes: true);
    uploadSeshProgramChatMessage(
        chatId: chatId,
        onDone: (docId) {},
        message: ChatMessage(
                content: AppLanguage.newStudyWasAdded,
                isInformationLine: true,
                author: "",
                datetime: TimeStamp.now())
            .toMap());
  }

  Future removeStudyPostFromProgram({required String programId, required String studyId}) async =>
      await deleteDocumentListValue(
          collection: _programCollection,
          docId: programId,
          fieldKey: AppConstants.linkedStudyPosts,
          valueId: studyId,
          rawMatch: true);

  // SeshProgram Chat
  Future _createSeshProgramChat(
      {required String seshProgramId,
      required bool isGroup,
      required bool isSesh,
      required Position? creatorPosition,
      Function(String)? onDone}) async {
    await uploadNewCollectionDocument(
        collection: _seshProgramChatsCollection,
        value: ChatRoom(
                title: "",
                chatId: "",
                hasTitle: false,
                author: userId,
                participants: [userId],
                isGroupChat: isGroup,
                isMuraChat: false)
            .toMap(true),
        onDone: (String chatId) {
          updateDocumentField(
              collection: isSesh ? _seshCollection : _programCollection,
              docId: seshProgramId,
              update: {AppConstants.chatId: chatId});
          onDone?.call(chatId);
        });
  }

  Future deleteSeshProgramChat({required String chatId}) async {
    await getCollectionQuery(
            collection: _seshProgramChatsCollection,
            id: chatId,
            subCollection: _chatParticipantsSubCollection)
        .get()
        .then((snapshot) {
      for (DocumentSnapshot doc in snapshot.docs) {
        doc.reference.delete();
      }
    });
    await getCollectionQuery(
            collection: _seshProgramChatsCollection,
            id: chatId,
            subCollection: _messagesSubCollection)
        .get()
        .then((snapshot) {
      for (DocumentSnapshot doc in snapshot.docs) {
        doc.reference.delete();
      }
    });
    await deleteDocument(collection: _seshProgramChatsCollection, document: chatId);
  }

  Future uploadSeshProgramChatMessage(
          {required String chatId,
          required Map<String, dynamic> message,
          required Function(String docId) onDone}) =>
      uploadNewSubCollectionDocument(
          collection: _seshProgramChatsCollection,
          document: chatId,
          subCollection: _messagesSubCollection,
          value: message,
          onDone: onDone);
  updateSeshProgramChatMessage(
          {required String chatId,
          required Map<String, dynamic> message,
          required String messageId}) =>
      updateSubCollectionDocument(
          collection: _seshProgramChatsCollection,
          documentId: chatId,
          subCollection: _messagesSubCollection,
          subDocumentId: messageId,
          update: message);
  Stream getSeshProgramChat({required String chatId}) =>
      getDocumentStream(collection: _seshProgramChatsCollection, document: chatId);
  Stream getChatParticipant({required String chatId, required String memberId}) =>
      getSubCollectionDocumentStream(
          collection: _seshProgramChatsCollection,
          subCollection: _chatParticipantsSubCollection,
          idBreakdown: false,
          id: chatId,
          subDocumentId: memberId);
  Future getChatParticipantSnapshot({required String chatId, required String memberId}) =>
      getSubCollectionDocumentSnapshot(
          collection: _seshProgramChatsCollection,
          subCollection: _chatParticipantsSubCollection,
          idBreakdown: false,
          id: chatId,
          subDocumentId: memberId);

  Future getChatParticipantsSnapshot({required String chatId}) =>
      getSubCollectionDocumentSnapshot(
          collection: _seshProgramChatsCollection,
          subCollection: _chatParticipantsSubCollection,
          idBreakdown: false,
          id: chatId);
  Stream getSeshProgramChatParticipants(
          {required String chatId, Query Function(CollectionReference collection)? queryFilter}) =>
      getCollectionQuery(
              collection: _seshProgramChatsCollection,
              subCollection: _chatParticipantsSubCollection,
              id: chatId,
              queryFilter: queryFilter)
          .snapshots();

  Future<void> addMemberToSeshProgramChat(
      {required String chatId,
      required String memberUserId,
      required Map<String, dynamic> chatMember}) async {
    await updateDocumentField(collection: _seshProgramChatsCollection, docId: chatId, update: {
      AppConstants.participantIds: FieldValue.arrayUnion([memberUserId])
    });
    await uploadNewSubCollectionDocument(
        collection: _seshProgramChatsCollection,
        document: chatId,
        subCollection: _chatParticipantsSubCollection,
        subDocument: memberUserId,
        value: chatMember);
  }

  Future<void> updateMemberInSeshProgramChat({
    required String chatId,
    required String memberUserId,
    required Map<String, dynamic> updatedChatMember,
  }) =>
      updateSubCollectionDocument(
          collection: _seshProgramChatsCollection,
          documentId: chatId,
          subCollection: _chatParticipantsSubCollection,
          subDocumentId: memberUserId,
          update: updatedChatMember);

  Future<void> removeMemberFromSeshProgramChat(
      {required String chatId, required String userToRemoveId}) async {
    await deleteSubDocument(
        collection: _seshProgramChatsCollection,
        documentId: chatId,
        subCollection: _chatParticipantsSubCollection,
        subDocumentId: userToRemoveId,
        idBreakdown: false);
    await updateDocumentField(collection: _seshProgramChatsCollection, docId: chatId, update: {
      AppConstants.participantIds: FieldValue.arrayRemove([userToRemoveId])
    });
  }

  Future updateSeshProgramChatLastOpened(
          {required String seshProgramChatId, required String userIdJoining}) =>
      updateSubCollectionDocument(
          collection: _seshProgramChatsCollection,
          documentId: seshProgramChatId,
          subCollection: _chatParticipantsSubCollection,
          subDocumentId: userIdJoining,
          update: {AppConstants.lastOpened: Timestamp.now()});

  //*************** General Methods ***************

  // query Methods
  Query getCollectionQuery(
      {required String collection,
      String? id,
      String? subCollection,
      String? subDocumentId,
      String? subSubCollection,
      String? subSubDocumentId,
      String? thirdSubCollection,
      Query Function(CollectionReference collection)? queryFilter}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    if (id != null && subCollection != null) {
      collectionRef = collectionRef.doc(id).collection(subCollection);
      if (subDocumentId != null && subSubCollection != null) {
        collectionRef = collectionRef.doc(subDocumentId).collection(subSubCollection);
        if (subSubDocumentId != null && thirdSubCollection != null) {
          collectionRef = collectionRef.doc(subSubDocumentId).collection(thirdSubCollection);
        }
      }
    }
    return queryFilter?.call(collectionRef) ?? collectionRef;
  }

  Future<int> getCollectionDocumentCount(
      {required String collection,
      String? id,
      String? subCollection,
      String? subDocumentId,
      String? subSubCollection,
      String? subSubDocumentId,
      String? thirdSubCollection,
      Query Function(CollectionReference collection)? queryFilter}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    if (id != null && subCollection != null) {
      collectionRef = collectionRef.doc(id).collection(subCollection);
      if (subDocumentId != null && subSubCollection != null) {
        collectionRef = collectionRef.doc(subDocumentId).collection(subSubCollection);
        if (subSubDocumentId != null && thirdSubCollection != null) {
          collectionRef = collectionRef.doc(subSubDocumentId).collection(thirdSubCollection);
        }
      }
    }
    AggregateQuerySnapshot query =
        await (queryFilter?.call(collectionRef) ?? collectionRef).count().get();
    return query.count ?? 0;
  }

  // Download
  Stream<DocumentSnapshot> getSubCollectionDocumentStream(
      {required String collection,
      required String subCollection,
      required String id,
      String? subDocumentId,
      bool idBreakdown = true}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final addressParts = id.databaseAddressParts;
    return firestore
        .collection(collection)
        .doc(idBreakdown ? addressParts[0] : id)
        .collection(subCollection)
        .doc(idBreakdown ? addressParts[1] : subDocumentId)
        .snapshots();
  }

  Future<DocumentSnapshot> getSubCollectionDocumentSnapshot(
      {required String collection,
      required String id,
      required String subCollection,
      String? subDocumentId,
      String? secondSubCollection,
      String? secondSubDocId,
      bool idBreakdown = true}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final addressParts = id.databaseAddressParts;
    DocumentReference document = firestore
        .collection(collection)
        .doc(idBreakdown ? addressParts[0] : id)
        .collection(subCollection)
        .doc(idBreakdown ? addressParts[1] : subDocumentId);
    if (secondSubCollection != null && secondSubDocId != null) {
      return document.collection(secondSubCollection).doc(secondSubDocId).get();
    }
    return document.get();
  }

  DocumentReference getSubDocument(
      {required String collection, required String subCollection, required String pathId}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final addressParts = pathId.databaseAddressParts;
    return firestore
        .collection(collection)
        .doc(addressParts[0])
        .collection(subCollection)
        .doc(addressParts[1]);
  }

  getCollection(
      {required DownloadMethod method,
      required String collection,
      Query<Map<String, dynamic>> Function(CollectionReference<Map<String, dynamic>> collection)?
          filterBy}) {
    final collectionRef = FirebaseFirestore.instance.collection(collection);
    if (filterBy != null) {
      return method == DownloadMethod.future
          ? filterBy.call(collectionRef).get()
          : filterBy.call(collectionRef).snapshots();
    } else {
      return method == DownloadMethod.future ? collectionRef.get() : collectionRef.snapshots();
    }
  }

  getSubCollection(
      {required DownloadMethod method,
      required String collection,
      required String docId,
      required String subCollection,
      String? subDocId,
      String? secondSubCollection,
      String? secondSubDocId,
      String? thirdSubCollection}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef =
        firestore.collection(collection).doc(docId).collection(subCollection);
    if (subDocId != null && secondSubCollection != null) {
      collectionRef = collectionRef.doc(subDocId).collection(secondSubCollection);
    }
    if (secondSubDocId != null && thirdSubCollection != null) {
      collectionRef = collectionRef.doc(secondSubDocId).collection(thirdSubCollection);
    }
    return method == DownloadMethod.future ? collectionRef.get() : collectionRef.snapshots();
  }

  Stream<DocumentSnapshot> getUserDocumentStream({required String collection}) =>
      getDocumentStream(collection: collection, document: userId);

  Stream<DocumentSnapshot> getDocumentStream(
      {required String collection, required String document}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference documentRef = collectionRef.doc(document);
    return documentRef.snapshots();
  }

  Future<DocumentSnapshot> getUserDocumentSnapshot({required String collection}) =>
      getDocumentSnapshot(collection: collection, document: userId);
  Future<DocumentSnapshot> getDocumentSnapshot(
      {required String collection, required String document}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference documentRef = collectionRef.doc(document);
    return await documentRef.get();
  }

  Future<List<DocumentSnapshot<Object?>>?> getGeoQueryDocuments(
      {required String collection,
      required String field,
      required Position? center,
      required double radius}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final geo = GeoFlutterFire();

    if (center == null) return null;

    GeoFirePoint epiCenter = geo.point(latitude: center.latitude, longitude: center.longitude);
    var collectionReference = firestore.collection(collection);

    return geo
        .collection(collectionRef: collectionReference)
        .within(center: epiCenter, radius: radius, field: field)
        .first;
  }

  Stream<List<DocumentSnapshot<Object?>>> getGeoQueryDocumentsStream(
      {required String collection,
      required String field,
      required Position center,
      required double radius}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final geo = GeoFlutterFire();

    GeoFirePoint epiCenter = geo.point(latitude: center.latitude, longitude: center.longitude);
    var collectionReference = firestore.collection(collection);

    return geo
        .collection(collectionRef: collectionReference)
        .within(center: epiCenter, radius: radius, field: field);
  }

  Future<Map<String, Map<String, dynamic>>> getListOfDocumentsFromListWithId(
      {required String collection,
      required List<String> documentIds,
      bool userDocDrilldown = false,
      String? fieldKey,
      String? outerUserId}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    Map<String, Map<String, dynamic>> documentDataMap = {};
    DocumentReference document;
    if (userDocDrilldown && fieldKey != null) {
      document = collectionRef.doc(outerUserId);
      document.get().then((value) {
        if (value.data() != null) {
          Map<String, dynamic> map = value.data() as Map<String, dynamic>;
          List dataList = map[fieldKey];
          for (String docId in documentIds) {
            int index = dataList.indexWhere((e) => e[AppConstants.id] == docId);
            if (index != -1) documentDataMap[docId] = dataList[index];
          }
        }
      });
    } else {
      if (documentIds.isNotEmpty) {
        int size = 10;
        int length = documentIds.length;
        List<List> groupsOfTen = [];
        for (var x = 0; x < length; x += size) {
          var end = (x + size < length) ? x + size : length;
          groupsOfTen.add(documentIds.sublist(x, end));
        }
        for (List chunk in groupsOfTen) {
          await collectionRef.where(FieldPath.documentId, whereIn: chunk).get().then((value) {
            for (QueryDocumentSnapshot doc in value.docs) {
              if (doc.data() != null) {
                documentDataMap[doc.id] = doc.data() as Map<String, dynamic>;
              }
            }
          });
        }
      }
    }
    return documentDataMap;
  }

  Future<Map<String, Map<String, dynamic>>> getListOfSubCollectionDocuments(
      {required String collection,
      required docId,
      required String subCollection,
      required List<String> subDocumentIds}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference document = collectionRef.doc(docId);
    CollectionReference subCollectionRef = document.collection(subCollection);
    Map<String, Map<String, dynamic>> documentDataMap = {};
    if (subDocumentIds.isNotEmpty) {
      int size = 10;
      int length = subDocumentIds.length;
      List<List> groupsOfTen = [];
      for (var x = 0; x < length; x += size) {
        var end = (x + size < length) ? x + size : length;
        groupsOfTen.add(subDocumentIds.sublist(x, end));
      }
      try {
        for (List chunk in groupsOfTen) {
          await subCollectionRef.where(FieldPath.documentId, whereIn: chunk).get().then((value) {
            for (QueryDocumentSnapshot doc in value.docs) {
              if (doc.data() != null) {
                documentDataMap[doc.id] = doc.data() as Map<String, dynamic>;
              }
            }
          });
        }
      } catch (e) {
        debugPrint('$e');
      }
    }
    return documentDataMap;
  }

  Future<Map<String, dynamic>> getDocumentFromListWithId(
      {required String collection,
      required String documentId,
      bool userDocDrilldown = false,
      String? fieldKey,
      String? outerUserId,
      String? customMatchKey}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference document;
    Map<String, dynamic> result = {};
    if (userDocDrilldown && fieldKey != null) {
      document = collectionRef.doc(outerUserId);
      await document.get().then((value) {
        if (value.data() != null) {
          Map<String, dynamic> map = value.data() as Map<String, dynamic>;
          List dataList = map[fieldKey];
          String matchKey = AppConstants.id;
          if (customMatchKey != null) matchKey = customMatchKey;
          int index = dataList.indexWhere((e) => e[matchKey] == documentId);
          if (index != -1) result = dataList[index];
        }
      });
    } else {
      document = collectionRef.doc(documentId);
      await document.get().then((value) {
        if (value.data() != null) result = value.data() as Map<String, dynamic>;
      });
    }
    return result;
  }

  // Update

  void updateSubDocumentField(
      {required String collection,
      required String subCollection,
      required String pathId,
      required Map<String, dynamic> update}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final addressParts = pathId.databaseAddressParts;
    final document = firestore
        .collection(collection)
        .doc(addressParts[0])
        .collection(subCollection)
        .doc(addressParts[1]);
    document
        .update(update)
        .then((value) => debugPrint("Field successfully updated"))
        .catchError((error) => debugPrint("Failed to update field"));
  }

  Future<void> updateSubCollectionDocument(
      {required String collection,
      required String documentId,
      required String subCollection,
      required String subDocumentId,
      String? secondSubCollection,
      String? secondSubDocumentId,
      String? thirdSubCollection,
      String? thirdSubDocumentId,
      required Map<String, dynamic> update}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    DocumentReference document = firestore
        .collection(collection)
        .doc(documentId)
        .collection(subCollection)
        .doc(subDocumentId);
    if (secondSubCollection != null && secondSubDocumentId != null) {
      document = document.collection(secondSubCollection).doc(secondSubDocumentId);
    }
    if (thirdSubCollection != null && thirdSubDocumentId != null) {
      document = document.collection(thirdSubCollection).doc(thirdSubDocumentId);
    }
    await document
        .update(update)
        .then((value) => debugPrint("Field successfully updated"))
        .catchError((error) => debugPrint("Failed to update field: $error"));
  }

  Future<void> _updateAllSubCollectionDocuments(
      {required String collection,
      required String documentId,
      required String subCollection,
      String? subDocumentId,
      String? secondSubCollection,
      String? secondSubDocumentId,
      String? thirdSubCollection,
      required Map<String, dynamic> update}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef =
        firestore.collection(collection).doc(documentId).collection(subCollection);
    if (subDocumentId != null && secondSubCollection != null) {
      collectionRef = collectionRef.doc(subDocumentId).collection(secondSubCollection);
    }
    if (secondSubDocumentId != null && thirdSubCollection != null) {
      collectionRef = collectionRef.doc(secondSubDocumentId).collection(thirdSubCollection);
    }
    await collectionRef.get().then((querySnapshot) async {
      for (QueryDocumentSnapshot doc in querySnapshot.docs) {
        await doc.reference
            .update(update)
            .then((value) => debugPrint("Field successfully updated"))
            .catchError((error) => debugPrint("Failed to update field"));
      }
    });
  }

  Future<void> updateSubCollectionListValue(
      {required String collection,
      required String subCollection,
      required String pathId,
      required String fieldKey,
      required var update,
      Function(List update)? onDone,
      bool matchOnUserId = false,
      bool delete = false,
      bool rawMatch = false}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final addressParts = pathId.databaseAddressParts;
    final document = firestore
        .collection(collection)
        .doc(addressParts[0])
        .collection(subCollection)
        .doc(addressParts[1]);
    return FirebaseFirestore.instance
        .runTransaction((transaction) async {
          DocumentSnapshot snapshot = await transaction.get(document);

          if (!snapshot.exists) {
            debugPrint("Document doesn't exist");
            return false;
          }

          final currentData = (snapshot.data() ?? {}) as Map<String, dynamic>;
          final currentList = (currentData[fieldKey] ?? []) as List;
          int index = -1;
          if (rawMatch) {
            index = currentList.indexWhere((element) => element == update);
          } else if (matchOnUserId) {
            index = currentList.indexWhere((element) =>
                element.containsKey(AppConstants.userId) &&
                element[AppConstants.userId] == update[AppConstants.userId]);
          } else {
            index = currentList.indexWhere((element) =>
                element.containsKey(AppConstants.id) &&
                element[AppConstants.id] == update[AppConstants.id]);
          }

          if (delete && index != -1) {
            currentList.removeAt(index);
          } else if (index == -1) {
            currentList.add(update);
          } else {
            currentList[index] = update;
          }

          transaction.update(document, {fieldKey: currentList});
          onDone?.call(currentList);
          return true;
        })
        .then((value) => debugPrint("List successfully updated"))
        .catchError((error) => debugPrint("Failed to update list"));
  }

  Future<void> updateDocumentListValue(
      {required String collection,
      required String docId,
      required String fieldKey,
      required Map<String, dynamic> update,
      bool matchOnUserId = false,
      bool rawUpdate = true,
      String? customMatchKey}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference document = collectionRef.doc(docId);

    return await FirebaseFirestore.instance
        .runTransaction((transaction) async {
          DocumentSnapshot snapshot = await transaction.get(document);

          if (!snapshot.exists) {
            debugPrint("Document doesn't exit");
            return false;
          }

          final currentData = (snapshot.data() ?? {}) as Map<String, dynamic>;
          var currentList = (currentData[fieldKey] ?? []) as List;
          int index = -1;
          if (matchOnUserId) {
            index = currentList.indexWhere((element) =>
                element.containsKey(AppConstants.userId) &&
                element[AppConstants.userId] == update[AppConstants.userId]);
          } else if (customMatchKey != null) {
            index = currentList.indexWhere((element) =>
                element.containsKey(customMatchKey) &&
                element[customMatchKey] == update[customMatchKey]);
          } else {
            index = currentList.indexWhere((element) =>
                element.containsKey(AppConstants.id) &&
                (element[AppConstants.id] == update[AppConstants.id]));
          }
          if (index == -1) {
            currentList.add(update);
          } else {
            if (rawUpdate) {
              currentList[index] = update;
            } else {
              (currentList[index] as Map).updateAll((key, value) => update[key] ?? value);
            }
          }

          transaction.update(document, {fieldKey: currentList});

          return true;
        })
        .then((value) => debugPrint("List successfully updated"))
        .catchError((error) => debugPrint("Failed to update list"));
  }

  Future<bool> updateUserDocumentField(
          {required String collection,
          required Map<String, dynamic> update,
          mergeOrCreate = false}) async =>
      await updateDocumentField(
          collection: collection, docId: userId, update: update, mergeOrCreate: mergeOrCreate);

  Future<bool> updateDocumentField({
    required String collection,
    required String docId,
    required Map<String, dynamic> update,
    mergeOrCreate = false,
  }) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference document = collectionRef.doc(docId);
    bool result = false;

    if (mergeOrCreate) {
      await document.set(update, SetOptions(merge: true)).then((value) {
        debugPrint("Field successfully updated");
        result = true;
      }).catchError((error) {
        debugPrint("Failed to update field");
        result = false;
      });
    } else {
      await document.update(update).then((value) {
        debugPrint("Field successfully updated");
        result = true;
      }).catchError((error) {
        debugPrint("Failed to update field");
        result = false;
      });
    }

    return result;
  }
  // Upload

  Future<void> uploadNewSubCollectionDocument({
    required String collection,
    required String document,
    required String subCollection,
    String? subDocument,
    String? secondSubCollection,
    required Map<String, dynamic> value,
    Function(String docId)? onDone,
    String? secondSubDocId,
    String? thirdSubCollection,
    String? thirdSubDocId,
    bool merge = false,
  }) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference subcollection =
        firestore.collection(collection).doc(document).collection(subCollection);
    String? path;
    if (secondSubCollection != null && subDocument != null) {
      subcollection = subcollection.doc(subDocument).collection(secondSubCollection);
      path = secondSubDocId;
    } else if (subDocument != null) {
      final subdocument = subcollection.doc(subDocument);
      await subdocument
          .set(value, SetOptions(merge: merge))
          .whenComplete(() => debugPrint("successfuly uploaded"))
          .then((value) async {
        if (onDone != null) await onDone(subDocument);
      }).catchError((e) {
        debugPrint(e);
      });
      return;
    }
    if (secondSubDocId != null && thirdSubCollection != null) {
      subcollection = subcollection.doc(secondSubDocId).collection(thirdSubCollection);
      path = thirdSubDocId;
    }
    if (path != null) {
      await subcollection
          .doc(path)
          .set(value, SetOptions(merge: merge))
          .whenComplete(() => debugPrint("successfuly uploaded"))
          .then((value) {
        if (onDone != null) onDone(path!);
      }).catchError((e) {
        debugPrint(e);
      });
    } else {
      await subcollection
          .add(value)
          .whenComplete(() => debugPrint("successfuly uploaded"))
          .then((value) {
        if (onDone != null) onDone(value.id);
      }).catchError((e) {
        debugPrint(e);
      });
    }
  }

  Future<void> uploadUserDocument(
      {required String collection, required Map<String, dynamic> content}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference document = collectionRef.doc(userId);

    await document
        .set(content)
        .whenComplete(() => debugPrint("successfuly uploaded"))
        .catchError((e) => debugPrint(e));
  }

  Future uploadDocument(
      {required String collection,
      required String docId,
      required Map<String, dynamic> content}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference document = collectionRef.doc(docId);

    await document
        .set(content)
        .whenComplete(() => debugPrint("successfully uploaded"))
        .catchError((e) => debugPrint(e));
  }

  Future uploadNewCollectionDocument(
      {required String collection,
      required Map<String, dynamic> value,
      Function(String docId)? onDone}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final collectionRef = firestore.collection(collection);
    await collectionRef
        .add(value)
        .whenComplete(() => debugPrint("successfully uploaded"))
        .then((value) async {
      await onDone?.call(value.id);
    }).catchError((e) {
      debugPrint(e);
    });
  }

  // Append

  Future<void> appendValueToSubCollectionList(
      {required String collection,
      required String subCollection,
      required String pathId,
      required String fieldKey,
      required var value,
      Function(String)? onDone}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final addressParts = pathId.databaseAddressParts;
    final document = firestore
        .collection(collection)
        .doc(addressParts[0])
        .collection(subCollection)
        .doc(addressParts[1]);
    return FirebaseFirestore.instance.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(document);

      if (!snapshot.exists) {
        debugPrint("Document doesn't exit");
        return false;
      }

      final currentData = (snapshot.data() ?? {}) as Map<String, dynamic>;
      final currentList = (currentData[fieldKey] ?? []) as List;
      String newId = '${DateTime.now().toUtc().forID}${currentList.length}';
      if (value is Map<String, dynamic>) value[AppConstants.id] = newId;
      currentList.add(value);

      transaction.update(document, {fieldKey: currentList});
      if (onDone != null) onDone(newId);
      return true;
    }).then((value) {
      debugPrint("List successfully updated");
      return value;
    }).catchError((error) {
      debugPrint("Failed to update list");
      return false;
    });
  }

  Future<bool> appendValueToDocumentList(
      {required String collection,
      required String docId,
      required String fieldKey,
      required dynamic update,
      bool assignId = true,
      Function(String)? onDone,
      bool createIfNone = true,
      bool ignoreDupes = false,
      String? ignoreDupesFieldKey}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference document = collectionRef.doc(docId);

    return FirebaseFirestore.instance.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(document);

      if (!snapshot.exists) {
        debugPrint("Document doesn't exist");
        if (createIfNone) {
          await uploadDocument(collection: collection, docId: docId, content: {fieldKey: []});
          debugPrint("Created new doc with field key $fieldKey in $collection");
          return true;
        } else {
          return false;
        }
      }
      final currentData = (snapshot.data() ?? {}) as Map<String, dynamic>;
      final currentList = (currentData[fieldKey] ?? []) as List;
      if (ignoreDupes && ignoreDupesFieldKey != null) {
        if (currentList
            .where((e) => e[ignoreDupesFieldKey] == update[ignoreDupesFieldKey])
            .isNotEmpty) {
          debugPrint("Item already exists in list so it was not added");
          return false;
        }
      } else if (ignoreDupes) {
        if (currentList.where((e) => e == update).isNotEmpty) {
          debugPrint("Item already exists in list so it was not added");
          return false;
        }
      }
      if (update is Map<String, dynamic> && assignId) {
        update[AppConstants.id] = '${DateTime.now().toUtc().forID}${currentList.length}';
      }
      currentList.add(update);
      transaction.update(document, {fieldKey: currentList});
      onDone?.call(update[AppConstants.id]);
      return true;
    }).then((value) async {
      debugPrint("List successfully updated");
      return value;
    }).catchError((error) {
      debugPrint("Failed to update list");
      debugPrint(error.toString());
      return false;
    });
  }

  // Delete

  Future<bool?> deleteDocumentListValue({
    required String collection,
    required String docId,
    required String fieldKey,
    required String valueId,
    bool matchOnUserId = false,
    bool rawMatch = false,
    String? customMatchKey,
    Function()? onDone,
  }) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference document = collectionRef.doc(docId);

    return FirebaseFirestore.instance.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(document);

      if (!snapshot.exists) {
        debugPrint("Document doesn't exit");
        return false;
      }

      final currentData = (snapshot.data() ?? {}) as Map<String, dynamic>;
      var currentList = (currentData[fieldKey] ?? []) as List;
      int? index;
      String matchKey = AppConstants.id;
      if (customMatchKey != null) {
        matchKey = customMatchKey;
      } else if (matchOnUserId) {
        matchKey = AppConstants.userId;
      }

      if (rawMatch) {
        index = currentList.indexWhere((element) => element == valueId);
      } else {
        index = currentList
            .indexWhere((element) => element.containsKey(matchKey) && element[matchKey] == valueId);
      }
      if (index != -1) currentList.removeAt(index);

      transaction.update(document, {fieldKey: currentList});
    }).then((value) {
      debugPrint("List successfully updated");
      if (onDone != null) onDone();
    }).catchError((error) {
      debugPrint("Failed to update list");
    });
  }

  Future<void> deleteDocument({required String collection, required String document}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference documentRef = collectionRef.doc(document);

    await documentRef
        .delete()
        .whenComplete(() => debugPrint("successfuly deleted document"))
        .catchError((e) => debugPrint(e));
  }

  Future<void> deleteSubDocument(
      {required String collection,
      String? documentId,
      required String subCollection,
      String? subDocumentId,
      String? pathId,
      bool idBreakdown = true,
      String? secondSubCollection,
      String? secondSubDocumentId,
      String? thirdSubCollection,
      String? thirdSubDocumentId}) async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final addressParts = (pathId ?? "").databaseAddressParts;
    DocumentReference document = firestore
        .collection(collection)
        .doc(idBreakdown ? addressParts[0] : documentId)
        .collection(subCollection)
        .doc(idBreakdown ? addressParts[1] : subDocumentId);
    if (secondSubCollection != null && secondSubDocumentId != null) {
      document = document.collection(secondSubCollection).doc(secondSubDocumentId);
    }
    if (thirdSubCollection != null && thirdSubDocumentId != null) {
      document = document.collection(thirdSubCollection).doc(thirdSubDocumentId);
    }
    await document
        .delete()
        .whenComplete(() => debugPrint("successfuly deleted sub-document"))
        .catchError((e) => debugPrint(e));
  }

  void deleteDocumentField(
      {required String collection, required String docId, required String fieldKey}) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference collectionRef = firestore.collection(collection);
    DocumentReference document = collectionRef.doc(docId);
    document
        .update({fieldKey: FieldValue.delete()})
        .then((value) => {debugPrint("Field successfully deleted")})
        .catchError((error) => {debugPrint("Failed to delete field")});
  }

  // get list of users
  Future<List<UserInfo>> getInviteUsers(
      {required List<String> believers,
      required List<String> activeMembers,
      required List<String> expelled}) async {
    List<UserInfo> userList = [];

    try {
      for (String believerId in believers) {
        if (believerId == userId ||
            activeMembers.contains(believerId) ||
            expelled.contains(believerId)) continue;

        final querySnapshot =
            await FirebaseFirestore.instance.collection(_usersCollection).doc(believerId).get();
        UserInfo userData = UserInfo.fromSnapshot(querySnapshot, userId: querySnapshot.id);

        userList.add(userData);
      }
    } catch (e) {
      debugPrint('Error retrieving users: $e');
    }
    return userList;
  }

  Future<InviteGroup?> addInviteGroupToSeshProgram(
      {required userId, required String groupName, required bool isSesh}) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final collection = firestore.collection(_usersCollection).doc(userId).collection(
          isSesh ? _usersInviteGroupsSeshSubCollection : _usersInviteGroupsProgramSubCollection);

      final response = await collection.add({});

      final group = InviteGroup(
        groupId: response.id,
        title: groupName,
        members: [],
      );

      await collection.doc(response.id).update(group.toMap());
      return group;
    } catch (error) {
      debugPrint('$error');
    }
    return null;
  }

  Future<InviteGroups> fetchInviteGroups({required bool isSesh}) async {
    final firestore = FirebaseFirestore.instance;
    final collection = firestore.collection(_usersCollection).doc(userId).collection(
        isSesh ? _usersInviteGroupsSeshSubCollection : _usersInviteGroupsProgramSubCollection);

    final response = await collection.get();

    InviteGroups loadedGroups = InviteGroups();

    for (var element in response.docs) {
      loadedGroups.addGroup(InviteGroup.fromMap(element.data()));
    }

    return loadedGroups;
  }

  Future<void> addGroupMember(
      {required String userIdToAdd,
      required bool isSesh,
      required String groupId,
      Function()? onDone}) async {
    final collection =
        '$_usersCollection/$userId/${isSesh ? _usersInviteGroupsSeshSubCollection : _usersInviteGroupsProgramSubCollection}';
    await appendValueToDocumentList(
        collection: collection,
        docId: groupId,
        fieldKey: AppConstants.members,
        update: userIdToAdd,
        createIfNone: false,
        ignoreDupes: true,
        onDone: (p0) => onDone);
  }

  Future<void> deleteGroupMember(
      {required String userIdToRemove,
      required bool isSesh,
      required String groupId,
      Function()? onDone}) async {
    final collection =
        '$_usersCollection/$userId/${isSesh ? _usersInviteGroupsSeshSubCollection : _usersInviteGroupsProgramSubCollection}';
    await deleteDocumentListValue(
        collection: collection,
        docId: groupId,
        fieldKey: AppConstants.members,
        valueId: userIdToRemove,
        rawMatch: true,
        onDone: onDone);
  }

  Future<bool> deleteGroups({required List<String> selectedGroups, required bool isSesh}) async {
    final collection =
        '$_usersCollection/$userId/${isSesh ? _usersInviteGroupsSeshSubCollection : _usersInviteGroupsProgramSubCollection}';
    try {
      for (var groupId in selectedGroups) {
        await deleteDocument(collection: collection, document: groupId);
      }
      return true;
    } catch (err) {
      return false;
    }
  }

  Future<int?> getUserGroupsCount({
  required bool isSesh,
  required String forUserId,
}) async {
  final uid = forUserId.trim();
  if (uid.isEmpty) {
    return 0;
  }

  final firestore = FirebaseFirestore.instance;
  final col = firestore
      .collection(_usersCollection)
      .doc(uid)
      .collection(isSesh ? _usersInviteGroupsSeshSubCollection
                         : _usersInviteGroupsProgramSubCollection);

  final resp = await col.count().get();
  return resp.count;
}

  Future<void> updateGroupTitle(String groupId, String newTitle, bool isSesh) async {
    final collection =
        '$_usersCollection/$userId/${isSesh ? _usersInviteGroupsSeshSubCollection : _usersInviteGroupsProgramSubCollection}';
    await updateDocumentField(
        collection: collection, docId: groupId, update: {AppConstants.title: newTitle});
  }

  Future<void> inviteUserToSesh(
      {required String userIdToInvite, required Map<dynamic, dynamic> value}) async {
    await appendValueToDocumentList(
        collection: _usersCollection,
        docId: userIdToInvite,
        fieldKey: AppConstants.seshInvitesList,
        update: value,
        ignoreDupes: true);
  }

  Future<void> removeUserSeshInvite({required String invitedUserId, required String seshId}) async {
    await deleteDocumentListValue(
        collection: _usersCollection,
        docId: invitedUserId,
        fieldKey: AppConstants.seshInvitesList,
        valueId: seshId,
        customMatchKey: AppConstants.seshProgramId,
        rawMatch: false);
  }

  Future<void> inviteUserToProgram(
      {required String userIdToInvite, required Map<dynamic, dynamic> value}) async {
    await appendValueToDocumentList(
        collection: _usersCollection,
        docId: userIdToInvite,
        fieldKey: AppConstants.programInvites,
        update: value,
        ignoreDupes: true);
  }

  Future<void> removeUserProgramInvite(
      {required String invitedUserId, required String programId}) async {
    await deleteDocumentListValue(
        collection: _usersCollection,
        docId: invitedUserId,
        fieldKey: AppConstants.programInvites,
        valueId: programId,
        customMatchKey: AppConstants.seshProgramId,
        rawMatch: false);
  }

  Future<void> updateUserbelieverAcceptPreference(
          {required bool notAcceptingbelievers, required String userId}) =>
      updateDocumentField(
          collection: _usersCollection,
          docId: userId,
          update: {AppConstants.notAcceptingbelievers: notAcceptingbelievers},
          mergeOrCreate: true);

  Stream<DocumentSnapshot> notAcceptingBelieverMotivatorStream({required String userId}) {
    return FirebaseFirestore.instance.collection(_usersCollection).doc(userId).snapshots();
  }

  Future<void> updateUserMotivatorRequestAcceptPreference(
          {required bool notAcceptingMotivatorRequests, required String userId}) =>
      updateDocumentField(
          collection: _usersCollection,
          docId: userId,
          update: {AppConstants.notAcceptingMotivatorRequests: notAcceptingMotivatorRequests},
          mergeOrCreate: true);

  Future<void> updateUserPrivateAccountPreference(
          {required bool isPrivate, required String userId}) =>
      updateDocumentField(
          collection: _usersCollection,
          docId: userId,
          update: {AppConstants.isPrivate: isPrivate},
          mergeOrCreate: true);

  Future<Map<String, dynamic>?> checkIfSMSInviteAlreadySent({required String phoneNumber}) async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection(_smsInvitesCollection)
        .where(AppConstants.phoneNumber, isEqualTo: phoneNumber)
        .get();
    for (QueryDocumentSnapshot snapshot in querySnapshot.docs) {
      final json = DatabaseCleaningMethods.purifyDatabaseSnapshot(snapshot);
      if (json[AppConstants.phoneNumber] == phoneNumber) {
        return json;
      }
    }
    return null;
  }

  Future<void> inviteUserViaSMS(Map<String, dynamic> data) =>
      FirebaseFirestore.instance.collection(_smsInvitesCollection).add(data);

  Future<Map<String, dynamic>?> checkIfEmailInviteAlreadySent({required String email}) async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection(_emailInvitesCollection)
        .where(AppConstants.email, isEqualTo: email)
        .get();
    for (QueryDocumentSnapshot snapshot in querySnapshot.docs) {
      final json = DatabaseCleaningMethods.purifyDatabaseSnapshot(snapshot);
      if (json[AppConstants.email] == email) {
        return json;
      }
    }
    return null;
  }

  Future<void> inviteUserViaEmail(Map<String, dynamic> data) =>
      FirebaseFirestore.instance.collection(_emailInvitesCollection).add(data);

  Future<void> incrementUserProgramsJoinedCount({required UserInfo userInfo}) async {
    userInfo.incrementUserProgramsJoinedCount();
    await FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(userInfo.userId)
        .update(userInfo.toMap());
  }

  Future<void> setUserPin({required String pin, required String userId}) async {
    pin = Bcryption.encrypt(pin);
    await uploadNewSubCollectionDocument(
        collection: _usersCollection,
        document: userId,
        subCollection: _userPinCollection,
        subDocument: AppConstants.pin,
        value: {AppConstants.pin: pin});
  }

  Future<String> getUserPin({required String userId}) async {
    final snapshot = await getSubCollectionDocumentSnapshot(
        collection: _usersCollection,
        subCollection: _userPinCollection,
        id: userId,
        subDocumentId: AppConstants.pin,
        idBreakdown: false);
    return (snapshot.data() as Map)[AppConstants.pin];
  }

  Future<List<BelieverMotivator>> downloadUserbelieverMotivatorObjects(
      {required String userId, required BelieverMotivatorCollectionType collectionType}) async {
    List<BelieverMotivator> believersObjects = [];
    final believersListSnapshot = await FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(userId)
        .collection(believerMotivatorCollectionType(collectionType))
        .get();

    for (var doc in believersListSnapshot.docs) {
      believersObjects.add(BelieverMotivator.fromMap(doc.data()));
    }
    return believersObjects;
  }
 
  Future<bool> updateUserBelieverMotivatorRelation(
      {required String userID,
      required String motivatorID,
      required String newRelationValue,
      required BelieverMotivatorCollectionType collectionType}) async {
    await FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(userID)
        .collection(believerMotivatorCollectionType(collectionType))
        .doc(motivatorID)
        .update({"relation": newRelationValue});

    return true;
  }

  Future<bool> checkForgotQuestionFields({
    required String enteredFirstName,
    required String enteredMiddleInitials,
    required String enteredLastName,
    required String enteredAccountState,
    required String enteredUserMotivator,
    required String userID}) async {
      String? firstNameValid = validateEmptiness(enteredFirstName);
      String? middleInitialValid = validateEmptiness(enteredMiddleInitials);
      String? lastNameValid = validateEmptiness(enteredLastName);
      String? accountStateValid = validateEmptiness(enteredAccountState);
      String? userMotivValid = validateEmptiness(enteredUserMotivator);

      DocumentSnapshot<Map<String, dynamic>> userDetails = await FirebaseFirestore.instance
      .collection(_usersCollection)
      .doc(userID)
      .get();

      Map<String, dynamic> userDoc = userDetails.data()!;
      
      String dbFirstName = normalize(userDoc[_firstName]);
      String dbMiddleInit = normalize(userDoc[_middleInitial]);
      String dbLastName= normalize(userDoc[_lastName]);
      String dbAccountState = normalize(userDoc[_basedInStateOrigin]);
      List<dynamic> userMotivators = userDoc[_motivatorsList] ?? [];

      bool fieldsMatch =
        firstNameValid == dbFirstName && 
        middleInitialValid == dbMiddleInit &&
        lastNameValid == dbLastName &&
        accountStateValid == dbAccountState;
      bool motivatorMatchFound = false;

      for (String motivatorID in userMotivators.cast<String>()) {
        DocumentSnapshot<Map<String, dynamic>> motivatorDoc = await FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(motivatorID)
        .get();

        if (motivatorDoc.exists) {
          String motivatorFirstName = normalize(motivatorDoc[_firstName]);
          if (userMotivValid == motivatorFirstName) {
            motivatorMatchFound = true;
            break;            
          }
        }
      }
      
      if (fieldsMatch && motivatorMatchFound) {
        return true;
      }
      return false;
    }

    Future<Map<String, dynamic>?> getUserProgramLocation({ required dynamic authorID }) async {
      final List<String> ids = authorID is String ? [authorID] : List<String>.from(authorID);
      final userDetails = await FirebaseFirestore.instance
          .collection(_usersCollection)
          .where(FieldPath.documentId, whereIn: ids)
          .get();
          
      if(userDetails.docs.isNotEmpty) {
        final userData = userDetails.docs.first.data();
        final userLocation = {
          _basedInCountry: userData[_basedInCountry] ?? '',
          _phoneNumber: userData[_phoneNumber] ?? '',
        };
        return userLocation;
      }
      return null;
    }

  String believerMotivatorCollectionType(BelieverMotivatorCollectionType collType){
    switch(collType){
      case BelieverMotivatorCollectionType.believers: return _userbelieversCollection;
      case BelieverMotivatorCollectionType.believing: return _userbelievingCollection;
      case BelieverMotivatorCollectionType.motivators: return _userMotivatorsCollection;
      case BelieverMotivatorCollectionType.motivating: return _userMotivatingCollection;
    } 
  }

  /// Updates group averages for a sesh or program based on all posts with trackData
  Future<void> updateGroupAverages({String? seshId, String? programId}) async {
    assert(seshId != null || programId != null, 'Either seshId or programId must be provided');
    final firestore = FirebaseFirestore.instance;
    final postsQuery = await getCollection(
      method: DownloadMethod.future,
      collection: _villagePostCollection,
      filterBy: (collection) => collection.where(
      seshId != null ? AppConstants.seshId : AppConstants.programId,
      isEqualTo: seshId ?? programId,
      ),
    );
    final posts = postsQuery.docs.map((doc) => doc.data()).toList();
    if (posts.isEmpty) return;
    // Only consider posts with trackData
    final trackPosts = posts.where((p) => p[AppConstants.trackData] != null).toList();
    if (trackPosts.isEmpty) return;
    double sumTime = 0,
        sumDistance = 0,
        sumSpeed = 0,
        sumElevation = 0,
        sumPace = 0,
        sumCalories = 0;
    int count = 0;
    for (final post in trackPosts) {
      final td = post[AppConstants.trackData];
      if (td == null) continue;
      sumTime += (td[AppConstants.duration] ?? 0) is int ? td[AppConstants.duration] : 0;
      sumDistance += (td[AppConstants.distance] ?? 0) is num ? td[AppConstants.distance] : 0;
      sumSpeed += (td[AppConstants.maxSpeed] ?? 0) is num ? td[AppConstants.maxSpeed] : 0;
      sumElevation += (td[AppConstants.maxElevation] ?? 0) is num ? td[AppConstants.maxElevation] : 0;
      sumPace += (td[AppConstants.pace] ?? 0) is num ? td[AppConstants.pace] : 0;
      sumCalories += (td[AppConstants.calories] ?? 0) is num ? td[AppConstants.calories] : 0;
      count++;
    }
    if (count == 0) return;
    final avgTime = (sumTime / count).round();
    final avgDistance = sumDistance / count;
    final avgSpeed = sumSpeed / count;
    final avgElevation = sumElevation / count;
    final avgPace = sumPace / count;
    final avgCalories = sumCalories / count;
    final updateMap = {
      AppConstants.avgTime: avgTime,
      AppConstants.avgDistance: avgDistance,
      AppConstants.avgSpeed: avgSpeed,
      AppConstants.avgElevation: avgElevation,
      AppConstants.avgPace: avgPace,
      AppConstants.avgCalories: avgCalories,
    };
    if (seshId != null) {
      await firestore.collection(_seshCollection).doc(seshId).update(updateMap);
    } else if (programId != null) {
      await firestore.collection(_programCollection).doc(programId).update(updateMap);
    }
  }

  // --- Group Averages Update for Sesh/Program ---
  Future<void> updateGroupAveragesForSesh(String seshId) async {
      final postsQuery = await getCollection(
      method: DownloadMethod.future,
      collection: _villagePostCollection,
      filterBy: (collection) => collection.where(AppConstants.seshId, isEqualTo: seshId),
    );
    final posts = postsQuery.docs
        .map((doc) => doc.data())
        .where((data) => data[AppConstants.trackData] != null)
        .toList();
    if (posts.isEmpty) return;
    final times = posts.map((p) => (p[AppConstants.trackData][AppConstants.duration] ?? 0) as int).toList();
    final distances = posts.map((p) => (p[AppConstants.trackData][AppConstants.distance] ?? 0.0) as num).toList();
    final speeds = posts.map((p) => (p[AppConstants.trackData][AppConstants.maxSpeed] ?? 0.0) as num).toList();
    final elevations = posts.map((p) => (p[AppConstants.trackData][AppConstants.maxElevation] ?? 0.0) as num).toList();
    final paces = posts.map((p) => (p[AppConstants.trackData][AppConstants.pace] ?? 0.0) as num).toList();
    final calories = posts.map((p) => (p[AppConstants.trackData][AppConstants.calories] ?? 0.0) as num).toList();
    final avg = <String, dynamic>{
      AppConstants.avgTime: _avgInt(times),
      AppConstants.avgDistance: _avgNum(distances),
      AppConstants.avgSpeed: _avgNum(speeds),
      AppConstants.avgElevation: _avgNum(elevations),
      AppConstants.avgPace: _avgNum(paces),
      AppConstants.avgCalories: _avgNum(calories),
    };
    debugPrint('777888999 SESH AVG: $avg');
    await FirebaseFirestore.instance.collection(_seshCollection).doc(seshId).update(avg);
  }

  Future<void> updateGroupAveragesForProgram(String programId) async {
    final postsQuery = await FirebaseFirestore.instance
        .collection(_villagePostCollection)
        .where(AppConstants.programId, isEqualTo: programId)
        .get();
    final posts = postsQuery.docs
        .map((doc) => doc.data())
        .where((data) => data[AppConstants.trackData] != null)
        .toList();
    if (posts.isEmpty) return;
    final times = posts.map((p) => (p[AppConstants.trackData][AppConstants.duration] ?? 0) as int).toList();
    final distances = posts.map((p) => (p[AppConstants.trackData][AppConstants.distance] ?? 0.0) as num).toList();
    final speeds = posts.map((p) => (p[AppConstants.trackData][AppConstants.maxSpeed] ?? 0.0) as num).toList();
    final elevations = posts.map((p) => (p[AppConstants.trackData][AppConstants.maxElevation] ?? 0.0) as num).toList();
    final paces = posts.map((p) => (p[AppConstants.trackData][AppConstants.pace] ?? 0.0) as num).toList();
    final calories = posts.map((p) => (p[AppConstants.trackData][AppConstants.calories] ?? 0.0) as num).toList();
    final avg = <String, dynamic>{
      AppConstants.avgTime: _avgInt(times),
      AppConstants.avgDistance: _avgNum(distances),
      AppConstants.avgSpeed: _avgNum(speeds),
      AppConstants.avgElevation: _avgNum(elevations),
      AppConstants.avgPace: _avgNum(paces),
      AppConstants.avgCalories: _avgNum(calories),
    };
    debugPrint('777888999 PROGRAM AVG: $avg');
    await FirebaseFirestore.instance.collection(_programCollection).doc(programId).update(avg);
  }

  int _avgInt(List<int> values) =>
      values.isEmpty ? 0 : (values.reduce((a, b) => a + b) ~/ values.length);
  double _avgNum(List<num> values) =>
      values.isEmpty ? 0.0 : values.reduce((a, b) => a + b) / values.length;
  // --- End Group Averages Update ---
  
    /// Fetches group averages for a given sesh or program document.
  Future<Map<String, String>?> fetchGroupAverages({String? seshId, String? programId}) async {
    try {
      DocumentSnapshot? doc;
      if (programId != null) {
        final querySnapshot = await getCollection(
          method: DownloadMethod.future,
          collection: AppConstants.programs,
          filterBy: (collection) => collection.where(FieldPath.documentId, isEqualTo: programId),
        );
        doc = querySnapshot.docs.isNotEmpty ? querySnapshot.docs.first : null;
      } else if (seshId != null) {
        final querySnapshot = await getCollection(
          method: DownloadMethod.future,
          collection: AppConstants.seshes,
          filterBy: (collection) => collection.where(FieldPath.documentId, isEqualTo: seshId),
        );
        doc = querySnapshot.docs.isNotEmpty ? querySnapshot.docs.first : null;
      }
      if (doc == null || !doc.exists) {
        return null;
      }
      final data = doc.data() as Map<String, dynamic>;
      final avgMap = <String, String>{};
      if (data[AppConstants.avgTime] != null) {
        avgMap[AppConstants.avgTime] = data[AppConstants.avgTime].toString();
      }
      if (data[AppConstants.avgDistance] != null) {
        final distance = data[AppConstants.avgDistance];
        avgMap[AppConstants.avgDistance] = distance is num ? distance.toStringAsFixed(2) : distance.toString();
      }
      if (data[AppConstants.avgSpeed] != null) {
        final speed = data[AppConstants.avgSpeed];
        avgMap[AppConstants.avgSpeed] = speed is num ? speed.toStringAsFixed(2) : speed.toString();
      }
      if (data[AppConstants.avgElevation] != null) {
        final elevation = data[AppConstants.avgElevation];
        avgMap[AppConstants.avgElevation] = elevation is num ? elevation.toStringAsFixed(1) : elevation.toString();
      }
      if (data[AppConstants.avgPace] != null) {
        avgMap[AppConstants.avgPace] = data[AppConstants.avgPace].toString();
      }
      if (data[AppConstants.avgCalories] != null) {
        avgMap[AppConstants.avgCalories] = data[AppConstants.avgCalories].toString();
      }
      return avgMap;
    } catch (e) {
      debugPrint('${AppConstants.errorFetchingGroupAverages}: $e');
      return null;
    }
  }


/// Fetch all TrackData for a given sesh/program and activity (bcast)
/// [seshOrProgramId]: the id of the sesh or program
/// [isSesh]: true if sesh, false if program
/// [activityId]: the id of the activity/bcast (should match a field in TrackData, e.g. bcastId or similar)
/// Returns a list of TrackData for all participants who did the same activity
Future<List<TrackData>> fetchGroupTrackData({
  required String seshOrProgramId,
  required bool isSesh,
  required String activityId,
  String activityFieldName = AppConstants.bcastId, // change if your TrackData uses a different field
}) async {
  // ...removed debug print...
  // 1. Get participant IDs
  final collection = isSesh ? _seshCollection : _programCollection;
  final querySnapshot = await getCollection(
    method: DownloadMethod.future,
    collection: collection,
    filterBy: (col) => col.where(FieldPath.documentId, isEqualTo: seshOrProgramId),
  );
  final doc = querySnapshot.docs.isNotEmpty ? querySnapshot.docs.first : null;
  if (doc == null) {
    // ...removed debug print...
    return [];
  }
  final data = doc.data();
  if (data == null || data[AppConstants.participantIds] == null) {
    // ...removed debug print...
    return [];
  }
  // Defensive: force participantIds to be List<String>
  final List<dynamic> rawIds = data[AppConstants.participantIds];
  final List<String> participantIds = rawIds.whereType<String>().toList();
  if (participantIds.isEmpty) {
    // ...removed debug print...
    // ...removed debug print...
    return [];
  }

  // ...removed debug print...

  // 2. Query TrackData for each participant for this activity
  List<TrackData> allTrackData = [];
  for (final userId in participantIds) {
    // Assumes a subcollection 'track_data' under each user document
    // ...removed debug print...
    final snap = await FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(userId)
        .collection(AppConstants.trackData)
        .where(activityFieldName, isEqualTo: activityId)
        .get();
    // ...removed debug print...
    for (final doc in snap.docs) {
      try {
        allTrackData.add(TrackData.fromMap(doc.data()));
      } catch (e) {
        // === DEBUGGING: TrackData parse error ===
        // ...removed debug print...
        // ...removed debug print...
        // ...removed debug print...
        // ...removed debug print...
        // === END DEBUGGING ===
      }
    }
  }
  if (allTrackData.isEmpty) {
    // ...removed debug print...
  } else {
    // ...removed debug print...
  }
  return allTrackData;
}

String normalize (dynamic value) => value?.toString().trim().toLowerCase() ?? '';

String? validateEmptiness(value) {
  if(value.isEmpty) return null;

  return value.trim().toLowerCase();
}
}

enum BelieverMotivatorCollectionType { believers, believing, motivators, motivating }
