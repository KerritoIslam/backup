import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire3/geoflutterfire3.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/eval.dart';
import 'package:mura/objects/folder.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/health_card.dart';
import 'package:mura/objects/info_series.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/social_links.dart';
import 'package:mura/screens/address_finder/widget/location_input.dart';

import 'report.dart';

class UserInfo {
  List<String> subType;
  String basedInCity;
  String basedInStateRegion;
  Position? basedInPosition;
  bool basedInUS;
  List<Place>? starredLocations;
  DateTime? expertTrainerSince;
  int? numLocations;
  DateTime? established;
  List<String>? areaOfSpecialty = [];
  Credentials? credentials;
  String title;
  String businessName;
  String abbreviatedName;
  String subName;
  String slogan;
  String officeAddress;
  String firstName;
  String middleInitial;
  String lastName;
  String userType;
  String? familyType;
  String avatar;
  String userId;
  String sex;
  DateTime? dateOfBirth;
  bool isVerified;
  bool isCertified;
  bool isMaster;
  List<String>? believingList;
  List<String>? believersList;
  List<String>? motivatorsList;
  List<String>? motivatingList;
  List<String>? pendingMotivatorRequestsReceived;
  List<String>? pendingMotivatorRequestsSent;
  List<String>? pendingbelieveRequestsReceived;
  List<String>? pendingbelieveRequestsSent;
  List<String>? pendingMotivatorInvitesReceived;
  List<String>? pendingMotivatorInvitesSent;
  List<String>? seshes;
  List<String>? programs;
  List<DeletedProgram>? deletedPrograms;
  List<String>? joinedSeshes;
  List<String>? joinedPrograms;
  List<String>? firstExperiencesUsed;
  SocialLinks? socialLinks;
  bool presence;
  DateTime? lastSeen;
  List<String>? favesList;
  List<Report>? reports;
  InfoSeries? infoSeries;
  Checklist? checklist;
  DateTime? dateJoinedMura;
  String firstNameLower;
  String status;
  String lastNameLower;
  String businessNameLower;
  Set<String>? helpedTrained;
  List<Eval>? evals;
  String introVideo;
  String philosophy;
  PhoneNumberInfo? phoneNumberInfo;
  List<String>? programSGInvites;
  ProfileRestriction? profileRestriction;
  bool userNotAcceptingBelievers;
  bool userNotAcceptingMotivators;
  bool isPrivate;
  List<Folder>? studyFolders;
  List<Folder>? videoFolders;
  HealthCard? healthCard;
  List<Invite>? seshInvites;
  List<Invite>? programInvites;
  List<ProgramsJoinedCount>? programsJoinedCountList;
  Database database = Database();
  String phoneNumber;
  String email;

  UserInfo(
      {this.subType = const [],
      this.basedInCity = "",
      this.starredLocations,
      this.status = "",
      this.basedInStateRegion = "",
      this.basedInPosition,
      this.basedInUS = false,
      this.expertTrainerSince,
      this.numLocations,
      this.established,
      this.phoneNumberInfo,
      this.areaOfSpecialty,
      this.credentials,
      this.title = "",
      this.email = "",
      this.phoneNumber = "",
      this.businessName = "",
      this.abbreviatedName = "",
      this.subName = "",
      this.slogan = "",
      this.officeAddress = "",
      this.firstName = "",
      this.middleInitial = "",
      this.userType = "",
      this.familyType = "",
      this.lastName = "",
      this.avatar = "",
      this.userId = "",
      this.sex = "",
      this.dateOfBirth,
      this.isVerified = false,
      this.isCertified = false,
      this.isMaster = false,
      this.believersList,
      this.believingList,
      this.motivatorsList,
      this.motivatingList,
      this.pendingMotivatorRequestsReceived,
      this.pendingMotivatorRequestsSent,
      this.pendingbelieveRequestsReceived,
      this.pendingbelieveRequestsSent,
      this.pendingMotivatorInvitesReceived,
      this.pendingMotivatorInvitesSent,
      this.seshes,
      this.programs,
      this.deletedPrograms,
      this.joinedSeshes,
      this.joinedPrograms,
      this.firstExperiencesUsed,
      this.socialLinks,
      this.presence = false,
      this.lastSeen,
      this.favesList,
      this.reports,
      this.infoSeries,
      this.checklist,
      this.dateJoinedMura,
      this.firstNameLower = "",
      this.lastNameLower = "",
      this.businessNameLower = "",
      this.helpedTrained,
      this.evals,
      this.introVideo = "",
      this.philosophy = "",
      this.programSGInvites,
      this.profileRestriction,
      this.userNotAcceptingBelievers = false,
      this.userNotAcceptingMotivators = false,
      this.isPrivate = false,
      this.studyFolders,
      this.videoFolders,
      this.healthCard,
      this.seshInvites,
      this.programInvites,
      this.programsJoinedCountList}) {
    starredLocations = starredLocations ?? [];
    believingList = believingList ?? [];
    believersList = believersList ?? [];
    motivatorsList = motivatorsList ?? [];
    motivatingList = motivatingList ?? [];
    programsJoinedCountList = programsJoinedCountList ?? [];
    pendingMotivatorRequestsReceived = pendingMotivatorRequestsReceived ?? [];
    pendingMotivatorRequestsSent = pendingMotivatorRequestsSent ?? [];
    pendingbelieveRequestsReceived = pendingbelieveRequestsReceived ?? [];
    pendingbelieveRequestsSent = pendingbelieveRequestsSent ?? [];
    pendingMotivatorInvitesReceived = pendingMotivatorInvitesReceived ?? [];
    pendingMotivatorInvitesSent = pendingMotivatorInvitesSent ?? [];
    seshes = seshes ?? [];
    programs = programs ?? [];
    deletedPrograms = deletedPrograms ?? [];
    joinedSeshes = joinedSeshes ?? [];
    joinedPrograms = joinedPrograms ?? [];
    firstExperiencesUsed = firstExperiencesUsed ?? [];
    socialLinks = socialLinks ?? SocialLinks();
    favesList = favesList ?? [];
    reports = reports ?? [];
    infoSeries = infoSeries ?? InfoSeries();
    checklist = checklist ?? Checklist(userId: userId);
    helpedTrained = helpedTrained ?? {};
    evals = evals ?? [];
    programSGInvites = programSGInvites ?? [];
    studyFolders = studyFolders ?? [];
    videoFolders = videoFolders ?? [];
    seshInvites = seshInvites ?? [];
    programInvites = programInvites ?? [];
  }

  factory UserInfo.fromSnapshot(DocumentSnapshot snapshot,
      {String userId = ""}) {
    final userInfo = snapshot.data() as Map<String, dynamic>;
    if (userInfo.isEmpty) return UserInfo();
    return UserInfo.fromMap(userInfo, userId: userId);
  }

  factory UserInfo.fromMap(Map<String, dynamic> json, {String userId = ""}) {
    var output = UserInfo();
    final loc = json[AppConstants.basedInPosition] ?? {};
    final GeoPoint? point = loc['geopoint'];
    List subTypeList = json[AppConstants.subType] ?? [];
    List believer = json[AppConstants.believersList] ?? [];
    List believing = json[AppConstants.believingList] ?? [];
    List motivator = json[AppConstants.motivatorsList] ?? [];
    List motivating = json[AppConstants.motivatingList] ?? [];
    List pendingMotivatorRequestsReceivedList =
        json[AppConstants.pendingMotivatorRequestsReceived] ?? [];
    List pendingMotivatorRequestsSentList =
        json[AppConstants.pendingMotivatorRequestsSent] ?? [];
    List pendingbelieveRequestsReceivedList =
        json[AppConstants.pendingbelieveRequestsReceived] ?? [];
    List pendingbelieveRequestsSentList =
        json[AppConstants.pendingbelieveRequestsSent] ?? [];
    List pendingMotivatorInvitesReceivedList =
        json[AppConstants.pendingMotivatorInvitesReceived] ?? [];
    List pendingMotivatorInvitesSentList =
        json[AppConstants.pendingMotivatorInvitesSent] ?? [];
    List seshList = json[AppConstants.seshes] ?? [];
    List programList = json[AppConstants.programs] ?? [];
    List joinedSeshList = json[AppConstants.joinedSeshes] ?? [];
    List joinedProgramList = json[AppConstants.joinedPrograms] ?? [];
    var socialLinks = json[AppConstants.socialLinks];
    var infoSeries = json[AppConstants.infoSeries];
    var checklist = json[AppConstants.checklist];
    List firstExperiencesUsedList =
        json[AppConstants.firstExperiencesUsed] ?? [];
    List favesList = json[AppConstants.favesList] ?? [];
    List reportsList = json[AppConstants.reports] ?? [];
    List helpedTrainedList = json[AppConstants.helpedTrained] ?? [];
    List evalsList = json[AppConstants.evals] ?? [];
    List programSGInvitesList = json[AppConstants.programSGInvites] ?? [];
    Map<String, dynamic>? profileRestrictionMap =
        json[AppConstants.profileRestriction];
    List studyFoldersList = json[AppConstants.studyFolders] ?? [];
    List videoFoldersList = json[AppConstants.videoFolders] ?? [];
    List<Invite> seshInvitesList = [];
    if (json[AppConstants.seshInvitesList] != null) {
      seshInvitesList = (json[AppConstants.seshInvitesList] as List<dynamic>?)
              ?.map((e) => Invite.fromMap(e))
              .toList() ??
          [];
    }
    List<Place> starredLocationsList = [];
    if (json[AppConstants.starredLocations] != null) {
      starredLocationsList =
          (json[AppConstants.starredLocations] as List<dynamic>?)
                  ?.map((e) => Place.fromMap(e))
                  .toList() ??
              [];
    }
    List<Invite> programInvitesList = [];
    if (json[AppConstants.programInvites] != null) {
      programInvitesList = (json[AppConstants.programInvites] as List<dynamic>?)
              ?.map((e) => Invite.fromMap(e))
              .toList() ??
          []; // Use the null-aware operator to handle null case
    }
    List<DeletedProgram> deletedProgramList = [];
    if (json[AppConstants.deletedProgram] != null) {
      deletedProgramList = (json[AppConstants.deletedProgram] as List)
          .map((json) => DeletedProgram.fromMap(json))
          .toList();
    }
    var healthCardMap = json[AppConstants.healthCard];
    List programsJoinedCountList =
        json[AppConstants.programsJoinedCountList] ?? [];

    output = UserInfo(
        userId: json[AppConstants.userId] ?? userId,
        subType: subTypeList.map((e) => e.toString()).toList(),
        basedInCity: json[AppConstants.basedInCity] ?? "",
        basedInStateRegion: json[AppConstants.basedInStateRegion] ?? "",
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
                headingAccuracy: 0,
              )
            : null,
        basedInUS: json[AppConstants.basedInUS] ?? false,
        expertTrainerSince: json[AppConstants.expertTrainerSince] != null && json[AppConstants.expertTrainerSince] is! String ? (json[AppConstants.expertTrainerSince] as Timestamp?)?.toDate() : null,
        numLocations: json[AppConstants.numLocations],
        established: json[AppConstants.established]?.toDate(),
        areaOfSpecialty: (json[AppConstants.areaOfSpecialty] as List<dynamic>?)
                          ?.map((item) => item as String)
                          .toList() ?? [],
        email:json[AppConstants.email] ?? "",
        credentials: json[AppConstants.credentials] != null ? Credentials.fromMap(json[AppConstants.credentials]) : null,
        title: json[AppConstants.title] ?? "",
        businessName: json[AppConstants.businessName] ?? "",
        abbreviatedName: json[AppConstants.abbreviatedName] ?? "",
        subName: json[AppConstants.subName] ?? "",
        slogan: json[AppConstants.slogan] ?? "",
        officeAddress: json[AppConstants.officeAddress] ?? "",
        firstName: json[AppConstants.firstName] ?? "",
        middleInitial: json[AppConstants.middleInitial] ?? "",
        lastName: json[AppConstants.lastName] ?? "",
        userType: json[AppConstants.userType] ?? "",
        familyType: json[AppConstants.familyType] ?? "",
        status: json[AppConstants.status] ?? "",
        avatar: json[AppConstants.avatar] ?? "",
        sex: json[AppConstants.gender] ?? "",
        phoneNumberInfo: json[AppConstants.phoneInfo] != null ? PhoneNumberInfo.fromMap(json[AppConstants.phoneInfo]) : null,
        dateOfBirth: (json[AppConstants.dateOfBirth] as Timestamp?)?.toDate(),
        isVerified: json[AppConstants.isVerified] ?? false,
        isCertified: json[AppConstants.isCertified] ?? false,
        isMaster: json[AppConstants.isMaster] ?? false,
        believersList: believer.map((e) => e.toString()).toList(),
        motivatorsList: motivator.map((e) => e.toString()).toList(),
        believingList: believing.map((e) => e.toString()).toList(),
        starredLocations: starredLocationsList,
        motivatingList: motivating.map((e) => e.toString()).toList(),
        pendingMotivatorRequestsReceived: pendingMotivatorRequestsReceivedList
            .map((e) => e.toString())
            .toList(),
        pendingMotivatorRequestsSent:
            pendingMotivatorRequestsSentList.map((e) => e.toString()).toList(),
        pendingbelieveRequestsReceived: pendingbelieveRequestsReceivedList
            .map((e) => e.toString())
            .toList(),
        pendingbelieveRequestsSent:
            pendingbelieveRequestsSentList.map((e) => e.toString()).toList(),
        pendingMotivatorInvitesReceived: pendingMotivatorInvitesReceivedList
            .map((e) => e.toString())
            .toList(),
        pendingMotivatorInvitesSent:
            pendingMotivatorInvitesSentList.map((e) => e.toString()).toList(),
        seshes: seshList.map((e) => e.toString()).toList(),
        programs: programList.map((e) => e.toString()).toList(),
        deletedPrograms: deletedProgramList,
        joinedSeshes: joinedSeshList.map((e) => e.toString()).toList(),
        joinedPrograms: joinedProgramList.map((e) => e.toString()).toList(),
        firstExperiencesUsed:
            firstExperiencesUsedList.map((e) => e.toString()).toList(),
        socialLinks:
            socialLinks != null ? SocialLinks.fromMap(socialLinks) : null,
        infoSeries: infoSeries != null ? InfoSeries.fromMap(infoSeries) : null,
        checklist: checklist != null ? Checklist.fromMap(checklist) : null,
        presence: json[AppConstants.presence] ?? false,
        lastSeen: (json[AppConstants.lastSeen] as Timestamp?)?.toDate(),
        // faves: faves.map((e) => Fave.fromMap(e)).toList(),
        favesList: favesList.map((e) => e.toString()).toList(),
        reports: reportsList.map((e) => Report.fromMap(e)).toList(),
        firstNameLower:
            (json[AppConstants.firstName] ?? "").toString().toLowerCase(),
        lastNameLower:
            (json[AppConstants.lastName] ?? "").toString().toLowerCase(),
        businessNameLower:
            (json[AppConstants.businessName] ?? "").toString().toLowerCase(),
        dateJoinedMura:
            (json[AppConstants.dateJoinedMura] as Timestamp?)?.toDate(),
        profileRestriction: profileRestrictionMap != null
            ? ProfileRestriction.fromMap(profileRestrictionMap)
            : null,
        isPrivate: json[AppConstants.isPrivate] ?? false,
        userNotAcceptingBelievers: json[AppConstants.notAcceptingbelievers] ?? false,
        userNotAcceptingMotivators: json[AppConstants.notAcceptingMotivatorRequests] ?? false,
        helpedTrained: helpedTrainedList.map((e) => e.toString()).toSet(),
        evals: evalsList.map((e) => Eval.fromMap(e)).toList(),
        introVideo: json[AppConstants.introVideo] ?? "",
        philosophy: json[AppConstants.philosophy] ?? "",
        programSGInvites:
            programSGInvitesList.map((e) => e.toString()).toList(),
        studyFolders: studyFoldersList.map((e) => Folder.fromMap(e)).toList(),
        videoFolders: videoFoldersList.map((e) => Folder.fromMap(e)).toList(),
        healthCard: healthCardMap != null
            ? HealthCard.fromMap(healthCardMap)
            : HealthCard(),
        seshInvites: seshInvitesList,
        programInvites: programInvitesList,
        programsJoinedCountList: programsJoinedCountList
            .map((e) => ProgramsJoinedCount.fromMap(e))
            .toList(),
        phoneNumber: json[AppConstants.phoneNumber] ?? "");
    return output;
  }

  Map<String, dynamic> toMap() {
    final geo = GeoFlutterFire();
    Map<String, dynamic> userMap = {
      AppConstants.email: email,
      AppConstants.phoneInfo: phoneNumberInfo?.toMap(),
      AppConstants.phoneNumber: phoneNumber,
      AppConstants.starredLocations: starredLocations != null
          ? starredLocations!.map((e) => e.toMap()).toList()
          : [],
      AppConstants.basedInCity: basedInCity,
      AppConstants.basedInStateRegion: basedInStateRegion,
      AppConstants.basedInPosition: basedInPosition != null
          ? geo
              .point(
                  latitude: basedInPosition!.latitude,
                  longitude: basedInPosition!.longitude)
              .data
          : null,
      AppConstants.basedInUS: basedInUS,
      AppConstants.userType: userType,
      AppConstants.familyType : familyType,
      AppConstants.avatar: avatar,
      AppConstants.isVerified: isVerified,
      AppConstants.isCertified: isCertified,
      AppConstants.isMaster: isMaster,
      AppConstants.believingList: believingList,
      AppConstants.believersList: believersList,
      AppConstants.motivatorsList: motivatorsList ?? [],
      AppConstants.motivatingList: motivatingList ?? [],
      AppConstants.pendingMotivatorRequestsReceived:
          pendingMotivatorRequestsReceived,
      AppConstants.pendingMotivatorRequestsSent: pendingMotivatorRequestsSent,
      AppConstants.pendingbelieveRequestsReceived:
          pendingbelieveRequestsReceived,
      AppConstants.pendingbelieveRequestsSent: pendingbelieveRequestsSent,
      AppConstants.pendingMotivatorInvitesReceived:
          pendingMotivatorInvitesReceived,
      AppConstants.pendingMotivatorInvitesSent: pendingMotivatorInvitesSent,
      AppConstants.seshes: seshes,
      AppConstants.programs: programs,
      AppConstants.deletedProgram:
          deletedPrograms?.map((e) => e.toMap()).toList() ?? [],
      AppConstants.joinedSeshes: joinedSeshes,
      AppConstants.joinedPrograms: joinedPrograms,
      AppConstants.firstExperiencesUsed: firstExperiencesUsed,
      AppConstants.socialLinks: socialLinks?.toMap(),
      AppConstants.infoSeries: infoSeries?.toMap(),
      AppConstants.checklist: checklist?.toMap(),
      AppConstants.presence: presence,
      AppConstants.lastSeen: lastSeen,
      AppConstants.favesList: favesList,
      AppConstants.reports: reports?.map((e) => e.toMap()).toList() ?? [],
      AppConstants.dateJoinedMura: dateJoinedMura,
      AppConstants.profileRestriction: profileRestriction?.toMap(),
      AppConstants.isPrivate: isPrivate,
      AppConstants.notAcceptingbelievers: userNotAcceptingBelievers,
      AppConstants.notAcceptingMotivatorRequests: userNotAcceptingMotivators,
      AppConstants.programSGInvites: programSGInvites,
      AppConstants.healthCard: healthCard?.toMap(),
      AppConstants.seshInvitesList: seshInvites?.map((e) => e.toMap()).toList(),
      AppConstants.programInvites:
          programInvites?.map((e) => e.toMap()).toList(),
      AppConstants.programsJoinedCountList:
          programsJoinedCountList?.map((e) => e.toMap()).toList() ?? []
    };
    if (userType == AppConstants.business || familyType == AppConstants.business) {
      userMap.addAll({
        AppConstants.subType: subType,
        AppConstants.numLocations: numLocations,
        AppConstants.established: established ?? AppConstants.noValue,
        AppConstants.businessName: businessName,
        AppConstants.abbreviatedName: abbreviatedName,
        AppConstants.subName: subName,
        AppConstants.slogan: slogan,
        AppConstants.officeAddress: officeAddress,
        AppConstants.businessNameLower: businessName.trim().toLowerCase()
      });
    }
    if ([AppConstants.expert, AppConstants.trainer].contains(userType) || [AppConstants.expert, AppConstants.trainer].contains(familyType)) {
      userMap.addAll({
        AppConstants.subType: subType,
        AppConstants.expertTrainerSince:
            expertTrainerSince ?? AppConstants.noValue,
        AppConstants.areaOfSpecialty : areaOfSpecialty,
        AppConstants.credentials : credentials !=null ? credentials!.toMap() : [],
        AppConstants.title: title,
        AppConstants.evals: evals?.map((e) => e.toMap()).toList() ?? []
      });
    }
    if ([AppConstants.expert, AppConstants.trainer, AppConstants.business]
        .contains(userType) || [AppConstants.expert, AppConstants.trainer].contains(familyType)) {
      userMap.addAll({
        AppConstants.helpedTrained:
            (helpedTrained?.isEmpty ?? true) ? null : helpedTrained,
        AppConstants.introVideo: introVideo,
        AppConstants.philosophy: philosophy,
        AppConstants.studyFolders:
            studyFolders?.map((e) => e.toMap()).toList() ?? [],
        AppConstants.videoFolders:
            videoFolders?.map((e) => e.toMap()).toList() ?? []
      });
    }
    if (userType != AppConstants.business) {
      userMap.addAll({
        AppConstants.firstName: firstName,
        AppConstants.middleInitial: middleInitial,
        AppConstants.lastName: lastName,
        AppConstants.gender: sex,
        AppConstants.dateOfBirth: dateOfBirth,
        AppConstants.firstNameLower: firstName.trim().toLowerCase(),
        AppConstants.lastNameLower: lastName.trim().toLowerCase()
      });
    }
    return userMap;
  }

  UserType? getUserType() {
    return userTypeFromString(userType);
  }

  UserType? getFamilyType() {
    return familyTypeFromString(familyType);
  }

  void addbeliever(String believerId) {
    if (believersList != null) {
      believersList!.add(believerId);
    } else {
      believersList = [believerId];
    }
  }

  void removebeliever(String believerId) => believersList?.removeWhere((element) => element == believerId);

  void addbelieving(String believerId) {
    if (believingList != null) {
      believingList!.add(believerId);
    } else {
      believingList = [believerId];
    }
  }

  void removebelieving(String believerId) => believingList?.removeWhere((element) => element == believerId);

  void addPendingbelieveRequestsReceived(String value) => pendingbelieveRequestsReceived?.add(value);

  void addMotivator(String motivatorId) {
    if (motivatorsList != null) {
      motivatorsList!.add(motivatorId);
    } else {
      motivatorsList = [motivatorId];
    }
  }

  void removeMotivator(String motivatorId) => motivatorsList?.removeWhere((element) => element == motivatorId);

  void addMotivating(String motivatorId) {
    if (motivatingList != null) {
      motivatingList!.add(motivatorId);
    } else {
      motivatingList = [motivatorId];
    }
  }

  void removeMotivating(String motivatorId) => motivatingList?.removeWhere((element) => element == motivatorId);

  void addPendingMotivatorRequestsReceived(String value) {
    if (pendingMotivatorRequestsReceived == null) {
      pendingMotivatorRequestsReceived = [value];
    } else {
      pendingMotivatorRequestsReceived!.add(value);
    }
  }

  void addLocation(Place place) => starredLocations?.add(place);

  void removeLocation(Place place) => starredLocations
        ?.removeWhere((element) => element.placeId == place.placeId);

  String get fullName => generateFullName();
  String generateFullName({
    bool andTitle = false,
    bool andLastName = true,
    bool andMiddleInitial = true,
    bool lastInitialOnly = false,
    bool abbreviatedTitle = false
  }) {
    String result = firstName;
    if (andMiddleInitial) {
      result += " $middleInitial.";
    }
    if (andLastName) {
      String last = lastInitialOnly ? "${lastName[0]}." : lastName;
      result += " $last";
    }
    if (andTitle && title.isNotEmpty) {
      if(abbreviatedTitle){
        result = "${AppMethods.abbreviatedTitleStringFromConstant(title)} $result";
      }else{
        result = "${AppMethods.titleStringFromConstant(title)} $result";
      }
    }
    return result;
  }

  int? get age {
    if (dateOfBirth != null) {
      return DateTime.now().difference(dateOfBirth!).inDays ~/
          AppConstants.daysInAYear;
    } else {
      return null;
    }
  }

  bool get isMinor => age != null ? age! <= AppConstants.minorMaxAge : true;
  String get nbelieversString => nbelievers.toString();
  String get nMotivatorsString => nMotivators.toString();

  int get nbelievers => believersList?.length ?? 0;
  int get nMotivators => motivatorsList?.length ?? 0;

  String get basedIn {
    if (basedInCity.isNotBlank) {
      if (isMinor) {
        return basedInStateRegion;
      } else {
        return "$basedInCity, $basedInStateRegion";
      }
    } else {
      return basedInStateRegion;
    }
  }

  double? get averageRatingNumber {
    if (evals?.isNotEmpty ?? false) {
      double ratingsSum = 0;
      for (Eval eval in evals!) {
        ratingsSum += eval.ratingAsInt ?? 0;
      }
      return ratingsSum / evals!.length;
    }
    return null;
  }

  Rating? get averageRating {
    if (averageRatingNumber != null) {
      int roundedRating = averageRatingNumber!.round();
      switch (roundedRating) {
        case 1:
          return Rating.negative;
        case 2:
          return Rating.leanNegative;
        case 3:
          return Rating.neutral;
        case 4:
          return Rating.leanPositive;
        case 5:
          return Rating.positive;
      }
    }
    return null;
  }

  bool isInvitedTo(String seshProgramId, {required bool isSeshInvite}) {
    if (isSeshInvite) {
      return seshInvites
              ?.any((invite) => invite.seshProgramId == seshProgramId) ??
          false;
    } else {
      return programInvites
              ?.any((invite) => invite.seshProgramId == seshProgramId) ??
          false;
    }
  }

  void addInvite(
      String seshProgramId, String senderId, String email, String notes,
      {required bool isSeshInvite}) {
    seshInvites ??= [];
    programInvites ??= [];

    Invite newInvite = Invite(
        seshProgramId: seshProgramId,
        senderId: senderId,
        email: email,
        notes: notes);

    if (isSeshInvite) {
      if (!seshInvites!
          .any((invite) => invite.seshProgramId == seshProgramId)) {
        seshInvites!.add(newInvite);
      }
    } else {
      if (!programInvites!
          .any((invite) => invite.seshProgramId == seshProgramId)) {
        programInvites!.add(newInvite);
      }
    }
  }

  Future<List<Goal>> getUserGoals(String userId) async {
    DocumentSnapshot goalSnap =
        await database.downloadUserGoals(userId: userId);
    Map<String, dynamic> rawGoalData =
        DatabaseCleaningMethods.purifyDatabaseSnapshot(goalSnap);
    return ((rawGoalData[AppConstants.goals] ?? []) as List<dynamic>)
        .map<Goal>((goal) => Goal.fromMap(goal))
        .toList();
  }

  Future<bool> userHasMaxGoals(String userId) async {
    List userGoalsList = await getUserGoals(userId);
    return userGoalsList.length >= AppConstants.maxGoals;
  }

  Future<bool> alreadyHaveMaxGoals(String userId) => userHasMaxGoals(userId);

  int get getUserProgramsJoinedCountForToday {
    final now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    int count = 0;
    int? index =
        programsJoinedCountList?.indexWhere((element) => element.date == today);

    if (index != null && index != -1) {
      count = programsJoinedCountList![index].count;
    }
    return count;
  }

  void incrementUserProgramsJoinedCount() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    int? index =
        programsJoinedCountList?.indexWhere((element) => element.date == today);

    programsJoinedCountList?.removeWhere((element) => element.date != today);

    if (index != null && index != -1) {
      programsJoinedCountList![index] = ProgramsJoinedCount(
          date: today, count: programsJoinedCountList![index].count + 1);
    } else {
      programsJoinedCountList!.add(ProgramsJoinedCount(date: today, count: 1));
    }
  }

  int get programsJoinedToday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    int count = 0;
    int? index =
        programsJoinedCountList?.indexWhere((element) => element.date == today);

    if (index != null && index != -1) {
      count = programsJoinedCountList![index].count;
    }
    return count;
  }
}

class Invite {
  String seshProgramId;
  String senderId;
  final String email;
  final String notes;

  Invite(
      {required this.seshProgramId,
      required this.senderId,
      required this.email,
      required this.notes});

  Map<String, dynamic> toMap() {
    return {
      AppConstants.seshProgramId: seshProgramId,
      AppConstants.senderId: senderId,
      AppConstants.email: email,
      AppConstants.notes: notes,
    };
  }

  factory Invite.fromMap(Map<String, dynamic> json) {
    return Invite(
      seshProgramId: json[AppConstants.seshProgramId] ?? '',
      senderId: json[AppConstants.senderId] ?? '',
      email: json[AppConstants.email] ?? '',
      notes: json[AppConstants.notes] ?? AppConstants.inviteNoteMessage,
    );
  }
}

class ProgramsJoinedCount {
  DateTime date;
  int count;

  ProgramsJoinedCount({required this.date, required this.count});

  Map<String, dynamic> toMap() {
    return {
      AppConstants.date:
          DateTime(date.year, date.month, date.day, 0, 0, 0, 0, 0),
      AppConstants.count: count,
    };
  }

  factory ProgramsJoinedCount.fromMap(Map<String, dynamic> json) {
    return ProgramsJoinedCount(
      date: json[AppConstants.date].toDate(),
      count: json[AppConstants.count],
    );
  }
}

class DeletedProgram {
  DateTime deleteDate;
  Program program;

  DeletedProgram({required this.deleteDate, required this.program});

  factory DeletedProgram.fromMap(Map<String, dynamic> json) {
    return DeletedProgram(
        deleteDate: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.utcDateTime]) ?? DateTime.now(),
        program: Program.fromMap(json[AppConstants.program]));
  }

  Map<String, dynamic> toMap() => {
        AppConstants.utcDateTime: deleteDate,
        AppConstants.program: program.toMap()
      };
}


class PhoneNumberInfo{
  String phoneNumber;
  String countryCode;
   PhoneNumberInfo({required this.phoneNumber, required this.countryCode});
  Map<String, dynamic> toMap() {
    return {
      AppConstants.phoneNumber : phoneNumber,
      AppConstants.countryCode: countryCode,
    };
  }

  factory PhoneNumberInfo.fromMap(Map<String, dynamic> map) {
    return PhoneNumberInfo(
      phoneNumber: map[AppConstants.phoneNumber] ?? '',
      countryCode: map[AppConstants.countryCode] ?? '',
    );
  }
}
