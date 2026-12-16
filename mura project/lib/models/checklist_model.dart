import 'package:mura/extensions/string.dart';
import 'package:mura/objects/dash_info.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:flutter/material.dart';

import '../objects/user_info.dart';

class ChecklistModel extends Model {
  static ChecklistModel of(BuildContext context, {bool listen = true}) =>
      ScopedModel.of<ChecklistModel>(context, rebuildOnChange: listen);

  bool _hasGoal = false;
  bool _invitedMotivator = false;
  bool _hasSelfie = false;
  bool _hasPhilosophy = false;
  bool _hasIntroVideo = false;
  bool _createdProgram = false;
  bool _verifiedIdentity = false;
  bool _provenCertLicense = false;
  bool _createPurse = false;
  bool _locationShared = false;

  bool get hasGoal => _hasGoal;
  bool get invitedAMotivator => _invitedMotivator;
  bool get hasSelfie => _hasSelfie;
  bool get hasPhilosophy => _hasPhilosophy;
  bool get hasIntroVideo => _hasIntroVideo;
  bool get createdProgram => _createdProgram;
  bool get verifiedIdentity => _verifiedIdentity;
  bool get provenCertLicense => _provenCertLicense;
  bool get createPurse => _createPurse;
  bool get locationShared => _locationShared;

  set hasGoal(bool value) {
    _hasGoal = value;
    notifyListeners();
  }

  set invitedMotivator(bool value) {
    _invitedMotivator = value;
    notifyListeners();
  }

  set hasSelfie(bool value) {
    _hasSelfie = value;
    notifyListeners();
  }

  set hasPhilosophy(bool value) {
    _hasPhilosophy = value;
    notifyListeners();
  }

  set hasIntroVideo(bool value) {
    _hasIntroVideo = value;
    notifyListeners();
  }

  set createdProgram(bool value) {
    _createdProgram = value;
    notifyListeners();
  }

  set verifiedIdentity(bool value) {
    _verifiedIdentity = value;
    notifyListeners();
  }

  set provenCertLicense(bool value) {
    _provenCertLicense = value;
    notifyListeners();
  }

  set createPurse(bool value) {
    _createPurse = value;
    notifyListeners();
  }

  set locationShared(bool value) {
    _locationShared = value;
    notifyListeners();
  }

  processUserInfo(UserInfo userInfo) {
    _invitedMotivator =
        userInfo.pendingMotivatorInvitesSent!.isNotEmpty || userInfo.motivatorsList!.isNotEmpty;
    _hasSelfie = userInfo.avatar.isNotBlank;
    _createdProgram = userInfo.programs!.isNotEmpty;
    notifyListeners();
  }

  processUserGoals(List userGoals) {
    _hasGoal = userGoals.isNotEmpty;
    notifyListeners();
  }

  processDashInfo(DashInfo dashInfo) {
    _hasPhilosophy = dashInfo.philosophy.isNotBlank;
    _hasIntroVideo = dashInfo.introVideo.isNotBlank;
    _verifiedIdentity = dashInfo.identityVerificationPhoto.isNotBlank;
    _provenCertLicense = dashInfo.licenseCertProofPhotos!.isNotEmpty;
    notifyListeners();
  }

  //processSettings

  bool get profileChecklistComplete => _hasGoal && _invitedMotivator && _hasSelfie;

  bool get dashChecklistComplete => _hasPhilosophy && _hasIntroVideo && _createdProgram;

  bool get trackChecklistComplete => _locationShared;

  bool get settingsChecklistComplete => _verifiedIdentity && _provenCertLicense && _createPurse;

  bool get isChecklistComplete =>
      profileChecklistComplete &&
      dashChecklistComplete &&
      trackChecklistComplete &&
      settingsChecklistComplete;
}
