import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/user_info.dart';

import '../miscellaneous/constants/app_constants.dart';
import 'package:scoped_model/scoped_model.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

class Checklist {
  final String userId;
  late Database database;
  bool? goal;
  bool? motivator;
  bool? selfie;

  bool? philosophy;
  bool? video;
  bool? program;

  bool? verifyID;
  bool? proofCert;
  bool? proofDegree;
  bool? purse;

  bool? noCert;
  bool? noDegree;

  Checklist({
    required this.userId,
    this.goal,
    this.motivator,
    this.selfie,
    this.philosophy,
    this.video,
    this.program,
    this.verifyID,
    this.proofCert,
    this.proofDegree,
    this.purse,
    this.noCert,
    this.noDegree,
  }) {}
  int getFalseCount() {
    int falseCount = 0;
    if (goal == false || goal == null) falseCount++;
    if (motivator == false || motivator == null) falseCount++;
    if (selfie == false || selfie == null) falseCount++;
    if (philosophy == false || philosophy == null) falseCount++;
    if (video == false || video == null) falseCount++;
    if (program == false || program == null) falseCount++;
    if (verifyID == false || verifyID == null) falseCount++;
    if (noCert == false || noCert == null) {
      if (proofCert == false || proofCert == null) falseCount++;
    }
    if (noDegree == false || noDegree == null) {
      if (proofDegree == false || proofDegree == null) falseCount++;
    }
    if (purse == false || purse == null) falseCount++;
    
    return 0;
  }

  int checkProfile() {
    int falseCount = 0;
    if (goal == false || goal == null) falseCount++;
    if (motivator == false || motivator == null) falseCount++;
    if (selfie == false || selfie == null) falseCount++;

    return falseCount;
  }

  int checkDash() {
    int falseCount = 0;
    if (philosophy == false || philosophy == null) falseCount++;
    if (video == false || video == null) falseCount++;
    if (program == false || program == null) falseCount++;

    return falseCount;
  }
  int checkSettings() {
    int falseCount = 0;
    if (verifyID == false || verifyID == null) falseCount++;
    if (noCert == false || noCert == null) {
      if (proofCert == false || proofCert == null) falseCount++;
    }
    if (noDegree == false || noDegree == null) {
      if (proofDegree == false || proofDegree == null) falseCount++;
    }
    if (purse == false || purse == null) falseCount++;

    return falseCount;
  }

  factory Checklist.fromMap(Map<String, dynamic> json, {String userId = ""}) {
    return Checklist(
      goal: json[AppConstants.goal] ?? false,
      motivator: json[AppConstants.motivator] ?? false,
      selfie: json[AppConstants.selfie] ?? false,
      philosophy: json[AppConstants.philosophy] ?? false,
      video: json[AppConstants.video] ?? false,
      program: json[AppConstants.program] ?? false,
      verifyID: json[AppConstants.verifyID] ?? false,
      proofCert: json[AppConstants.proofCert] ?? false,
      proofDegree: json[AppConstants.proofDegree] ?? false,
      purse: json[AppConstants.purse] ?? false,
      noCert: json[AppConstants.noCert] ?? false,
      noDegree: json[AppConstants.noDegree] ?? false,
      userId: '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.goal: goal,
      AppConstants.motivator: motivator,
      AppConstants.selfie: selfie,
      AppConstants.philosophy: philosophy,
      AppConstants.video: video,
      AppConstants.program: program,
      AppConstants.verifyID: verifyID,
      AppConstants.proofCert: proofCert,
      AppConstants.proofDegree: proofDegree,
      AppConstants.purse: purse,
      AppConstants.noCert: noCert,
      AppConstants.noDegree: noDegree,
    };
  }

  getGoalStatus() async {
    try {
      Database database = Database(userId: userId);
      UserInfo currentUserInfo = UserInfo();
      DocumentSnapshot snapshot = await database.downloadUserInfo(userId: userId);
      currentUserInfo = UserInfo.fromSnapshot(snapshot);

      List<dynamic> goals = await currentUserInfo.getUserGoals(userId);

      Goal goalOne = goals[0];

      var userChecklistHolder = currentUserInfo.checklist;
      if (goals.length > 1 &&
          (userChecklistHolder!.goal == false || userChecklistHolder!.goal == null)) {
        userChecklistHolder!.goal = true;
        database.updateUserChecklist(update: userChecklistHolder.toMap());
      } else if (goalOne.deletedDate == null &&
          (userChecklistHolder!.goal == false || userChecklistHolder!.goal == null)) {
        userChecklistHolder!.goal = true;
        database.updateUserChecklist(update: userChecklistHolder.toMap());
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  getSelfieStatus() async {
    if (selfie != true) {
      try {
        Database database = Database(userId: userId);
        UserInfo currentUserInfo = UserInfo();
        DocumentSnapshot snapshot = await database.downloadUserInfo(userId: userId);
        currentUserInfo = UserInfo.fromSnapshot(snapshot);
        var avatar = currentUserInfo.avatar;

        var userChecklistHolder = currentUserInfo.checklist;
        if (avatar != "") {
          userChecklistHolder!.selfie = true;
          database.updateUserChecklist(update: userChecklistHolder.toMap());
        }
      } catch (error) {
        print('Error: $error');
      }
    }
  }

  getPhilosophyStatus() async {
    if (philosophy != true) {
      try {
        Database database = Database(userId: userId);
        UserInfo currentUserInfo = UserInfo();
        DocumentSnapshot snapshot = await database.downloadUserInfo(userId: userId);
        currentUserInfo = UserInfo.fromSnapshot(snapshot);
        var philosophy = currentUserInfo.philosophy;
        var userChecklistHolder = currentUserInfo.checklist;
        if (philosophy != "") {
          userChecklistHolder!.philosophy = true;
          database.updateUserChecklist(update: userChecklistHolder.toMap());
        }
      } catch (error) {
        print('Error: $error');
      }
    }
  }

  getVideoStatus() async {
    if (video != true) {
      try {
        Database database = Database(userId: userId);
        UserInfo currentUserInfo = UserInfo();
        DocumentSnapshot snapshot = await database.downloadUserInfo(userId: userId);
        currentUserInfo = UserInfo.fromSnapshot(snapshot);
        var video = currentUserInfo.introVideo;
        var userChecklistHolder = currentUserInfo.checklist;
        if (video != "") {
          userChecklistHolder!.video = true;
          database.updateUserChecklist(update: userChecklistHolder.toMap());
        }
      } catch (error) {
        print('Error: $error');
      }
    }
  }

  getProgramStatus() async {
    if (program != true) {
      try {
        Database database = Database(userId: userId);
        UserInfo currentUserInfo = UserInfo();
        DocumentSnapshot snapshot = await database.downloadUserInfo(userId: userId);
        currentUserInfo = UserInfo.fromSnapshot(snapshot);
        List<String>? program = currentUserInfo.programs ?? [];
        var userChecklistHolder = currentUserInfo.checklist;
        if (program.isNotEmpty) {
          userChecklistHolder!.program = true;
          database.updateUserChecklist(update: userChecklistHolder.toMap());
        }
      } catch (error) {
        print('Error: $error');
      }
    }
  }

  checkCredDegrStatus() async {
    if (proofCert != true) {
      try {
        Database database = Database(userId: userId);
        DocumentSnapshot snapshot = await database.downloadUserCredentials(userId: userId);
        Credentials userCredentials = Credentials();
        userCredentials = Credentials.fromSnapshot(snapshot);
        var userCerts = userCredentials.certifications ?? [];
        var userDegrees = userCredentials.degrees ?? [];

        UserInfo currentUserInfo = UserInfo();
        DocumentSnapshot userInfosnapshot = await database.downloadUserInfo(userId: userId);
        currentUserInfo = UserInfo.fromSnapshot(userInfosnapshot);
        var userChecklistHolder = currentUserInfo.checklist;

        if (userCerts.isEmpty) {
          userChecklistHolder!.noCert = true;
        }
        if (userDegrees.isEmpty) {
          userChecklistHolder!.noDegree = true;
        }
        if (userDegrees.isEmpty || userCerts.isEmpty) {
          database.updateUserChecklist(update: userChecklistHolder!.toMap());
        }
      } catch (error) {
        print('Error: $error');
      }
    }
  }
}
