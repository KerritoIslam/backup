import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:scoped_model/scoped_model.dart';

import '../controllers/firebase/user_authentication.dart';

class UserModel extends Model {
  static UserModel of(BuildContext context, {bool listen = true}) =>
      ScopedModel.of<UserModel>(context, rebuildOnChange: listen);

  UserType? _accountType;
  String _avatar = "";
  String _userId = "";
  String _title = "";
  String _firstName = "";
  String _lastName = "";
  String _middleInitial = "";
  String _status = "";
  String _basedInCity = "";
  String _basedInStateRegion = "";
  bool _basedInUS = false;
  DateTime? _dateOfBirth;
  String? _gender;
  bool _isCertified = false;
  bool _isVerified = false;
  ProfileRestriction? _profileRestriction;
  bool _isPrivate = false;
  bool _isMaster = false;

  String get avatar => _avatar;
  String get userId => _userId;
  String get title => _title;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String get middleInitial => _middleInitial;
  String get status => _status;
  String get fullName => "$_firstName $_lastName";
  String get basedInCity => _basedInCity;
  String get basedInStateRegion => _basedInStateRegion;
  String? get basedInCombinedString {
    if (_basedInCity.isNotEmpty && _basedInStateRegion.isNotEmpty) {
      return "$_basedInCity, $_basedInStateRegion";
    } else {
      return null;
    }
  }

  bool get basedInUS => _basedInUS;
  UserType? get accountType => _accountType;
  DateTime? get dateOfBirth => _dateOfBirth;
  int? get age => _dateOfBirth?.convertToAge;
  String? get gender => _gender;
  bool get isCertified => _isCertified;
  bool get isVerified => _isVerified;
  ProfileRestriction? get profileRestriction => _profileRestriction;
  bool get isPrivate => _isPrivate;
  bool get isMaster => _isMaster;
  bool get isMinor => dateOfBirth != null && dateOfBirth!.convertToAge < AppConstants.minorMaxAge;

  set middleInitial(String value) {
    _middleInitial = value;
    notifyListeners();
  }

  set userType(String value) {
    _accountType = userTypeFromString(value);
    notifyListeners();
  }

  set userId(String value) {
    _userId = value;
    notifyListeners();
  }

  set title(String value) {
    _title = value;
    notifyListeners();
  }

  set avatar(String value) {
    _avatar = value;
    notifyListeners();
  }

  set firstName(String value) {
    _firstName = value;
    notifyListeners();
  }

  set lastName(String value) {
    _lastName = value;
    notifyListeners();
  }

  set status(String value) {
    _status = value;
    notifyListeners();
  }

  set basedInCity(String value) {
    _basedInCity = value;
    notifyListeners();
  }

  set basedInStateRegion(String value) {
    _basedInStateRegion = value;
    notifyListeners();
  }

  set basedInUS(bool value) {
    _basedInUS = value;
    notifyListeners();
  }

  set dateOfBirth(DateTime? value) {
    _dateOfBirth = value;
    notifyListeners();
  }

  set gender(String? value) {
    _gender = value;
    notifyListeners();
  }

  set isCertified(bool value) {
    _isCertified = value;
    notifyListeners();
  }

  set isVerified(bool value) {
    _isVerified = value;
    notifyListeners();
  }

  set profileRestriction(ProfileRestriction? value) {
    _profileRestriction = value;
    notifyListeners();
  }

  set isPrivate(bool value) {
    _isPrivate = value;
    notifyListeners();
  }

  set isMaster(bool value) {
    _isMaster = value;
    notifyListeners();
  }
}
