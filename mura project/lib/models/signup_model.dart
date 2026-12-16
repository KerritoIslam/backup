import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/goal_suggestion.dart';
import 'package:mura/objects/leader.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:country_phone_validator/country_phone_validator.dart';

import '../miscellaneous/AppMethods.dart';
import '../miscellaneous/constants/app_constants.dart';
import '../miscellaneous/constants/app_language.dart';
import '../objects/user_info.dart';

class SignupModel extends Model {
  static SignupModel of(BuildContext context, {bool listen = true}) =>
      ScopedModel.of<SignupModel>(context, rebuildOnChange: listen);

  String _accountType = "";
  String _validationError = "";
  int? _inputIndex;
  bool _showNavigation = false;
  bool _submited = false;
  bool _emailAlreadyInUse = false;
  bool _sendingEmail = false;
  bool _sendingSms = false;
  bool _phoneAlreadyInUse = false;
  bool _isEmailCodeSent = false;
  bool _isSmsCodeSent = false;
  bool _isEmailCodeVerified = false;
  bool _isSmsCodeVerified = false;
  bool _wrongEmailCodeVerified = false;
  bool _wrongSmsCodeVerified = false;
  String _emailVerificationCode = "";
  String _phoneVerificationCode = "";
  List<String> _sub3Titles = AppConstants.titles.toList();
  List<String> _subType = [];
  List<String> _disabledSubValues = [];
  bool _degreesEnabled = true;
  String _basedInCity = "";
  String _basedInStateRegion = "";
  String _emailValidationError = "";
  String _phoneValidationError = "";
  Position? _basedInPosition;
  bool _basedInUS = false;
  DateTime? _expertTrainerSince;
  String _numLocations = "";
  DateTime? _established;
  List<Leader> leaders = [];
  List<String> _areaOfSpecialty = [];
  String _title = "";
  Credentials credentials = Credentials();
  String _businessName = "";
  String _abbreviatedName = "";
  String _subName = "";
  String _slogan = "";
  String _officeAddress = "";
  String _firstName = "";
  String _middleInitial = "";
  String _lastName = "";
  String _gender = "";
  String _phone = "";
  String _countryCode = "";
  String _isoCode = "";
  String _email = "";
  DateTime? _dateOfBirth;
  String _pin = "";
  String _password = "";
  String _confirmPassword = "";
  DateTime? _dateJoinedMura;
  int _subSectionIndex = 0;
  SignupFlex _topLogoFlex = SignupFlex.small;
  SignupFlex _mainInputFlex = SignupFlex.large;
  bool _canAdvance = true;
  int _visibleTextFieldsLength = 1;

  final List<Goal> _goals = [Goal.defaultGoal()];
  final List<GoalSuggestion> _goalSuggestions = [
    GoalSuggestion(goal: Goal.default5kGoal(), message: AppLanguage.goalPu5k),
    GoalSuggestion(
        goal: Goal.defaultMarathonGoal(), message: AppLanguage.goalPuMarathon),
  ];

  String get emailValidationError => _emailValidationError;
  String get phoneValidationError => _phoneValidationError;
  bool get showNavigation => _showNavigation;
  bool get emailAlreadyInUser => _emailAlreadyInUse;
  bool get phoneAlreadyInUse => _phoneAlreadyInUse;
  bool get sendingEmail => _sendingEmail;
  bool get sendingSms => _sendingSms;
  String get emailVerificationCode => _emailVerificationCode;
  String get phoneVerificationCode => _phoneVerificationCode;
  bool get submited => _submited;
  bool get isEmailCodeSent => _isEmailCodeSent;
  bool get isSmsCodeSent => _isSmsCodeSent;
  bool get isEmailCodeVerified => _isEmailCodeVerified;
  bool get isSmsCodeVerified => _isSmsCodeVerified;
  bool get wrongEmailCodeVerified => _wrongEmailCodeVerified;
  bool get wrongSmsCodeVerified => _wrongSmsCodeVerified;
  String get firstName => _firstName;
  bool get degreeEnabled => _degreesEnabled;
  String get middleInitial => _middleInitial;
  String get accountType => _accountType;
  List<String> get subType => _subType;
  List<String> get areaOfSpecialty => _areaOfSpecialty;
  String get title => _title;
  String get businessName => _businessName;
  String get abbreviatedName => _abbreviatedName;
  String get subName => _subName;
  String get slogan => _slogan;
  String get officeAddress => _officeAddress;
  String get basedInCity => _basedInCity;
  String get basedInStateRegion => _basedInStateRegion;
  Position? get basedInPosition => _basedInPosition;
  bool get basedInUS => _basedInUS;
  DateTime? get expertTrainerSince => _expertTrainerSince;
  String get numLocations => _numLocations;
  DateTime? get established => _established;
  String get lastName => _lastName;
  String get gender => _gender;
  String get phone => _phone;
  String get countryCode => _countryCode;
  String get isoCode => _isoCode;
  String get fullPhoneNo => _countryCode + _phone;
  String get email => _email;
  String get age =>
      _dateOfBirth != null ? _dateOfBirth!.convertToAge.toString() : "";
  DateTime? get dateOfBirth => _dateOfBirth;
  String get pin => _pin;
  String get password => _password;
  String get confirmPassword => _confirmPassword;
  DateTime? get dateJoinedMura => _dateJoinedMura;
  int get subSectionIndex => _subSectionIndex;
  SignupFlex get topLogoFlex => _topLogoFlex;
  int get topLogoFlexInt => signUpFlexInt(_topLogoFlex);
  SignupFlex get mainInputFlex => _mainInputFlex;
  int get mainInputFlexInt => signUpFlexInt(_mainInputFlex);
  bool get canAdvance => _canAdvance;
  int get visibleTextFieldsLength => _visibleTextFieldsLength;


  List<Goal> get goals => _goals;
  List<GoalSuggestion> get goalSuggestions => _goalSuggestions;

  set emailValidationError(String value) {
    _emailValidationError = value;
    notifyListeners();
  }

  set phoneValidationError(String value) {
    _phoneValidationError = value;
    notifyListeners();
  }

  set accountType(String value) {
    if (_accountType != value) {
      _subType = [];
    }
    _accountType = value;
    notifyListeners();
  }

  set subType(List<String> value) {
    _subType = value;
    notifyListeners();
  }

  set showNavigation(bool value) {
    _showNavigation = value;
    notifyListeners();
  }

  set setDegreeEnabled(bool value) {
    _degreesEnabled = value;
    notifyListeners();
  }

  set emailAlreadyInUser(bool value) {
    _emailAlreadyInUse = value;
    notifyListeners();
  }

  set phoneAlreadyInUse(bool value) {
    _phoneAlreadyInUse = value;
    notifyListeners();
  }

  set sendingEmail(bool value) {
    _sendingEmail = value;
    notifyListeners();
  }

  set sendingSms(bool value) {
    _sendingSms = value;
    notifyListeners();
  }

  set submited(bool value) {
    _submited = value;
    notifyListeners();
  }

  set emailVerificationCode(String value) {
    _emailVerificationCode = value;
    notifyListeners();
  }

  set phoneVerificationCode(String value) {
    _phoneVerificationCode = value;
    notifyListeners();
  }

  set isSmsCodeSent(bool value) {
    _isSmsCodeSent = value;
    notifyListeners();
  }

  set isSmsCodeVerified(bool value) {
    _isSmsCodeVerified = value;
    notifyListeners();
  }

  set isEmailCodeVerified(bool value) {
    _isEmailCodeVerified = value;
    notifyListeners();
  }

  set wrongSmsCodeVerified(bool value) {
    _wrongSmsCodeVerified = value;
    notifyListeners();
  }

  set wrongEmailCodeVerified(bool value) {
    _wrongEmailCodeVerified = value;
    notifyListeners();
  }

  set isEmailCodeSent(bool value) {
    _isEmailCodeSent = value;
    notifyListeners();
  }

  set areaOfExpertise(List<String> value) {
    _areaOfSpecialty = value;
    notifyListeners();
  }

  set title(String value) {
    _title = value;
    notifyListeners();
  }

  set businessName(String value) {
    _businessName = value;
    notifyListeners();
  }

  set abbreviatedName(String value) {
    _abbreviatedName = value;
    notifyListeners();
  }

  set subName(String value) {
    _subName = value;
    notifyListeners();
  }

  set slogan(String value) {
    _slogan = value;
    notifyListeners();
  }

  set officeAddress(String value) {
    _officeAddress = value;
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

  set basedInPosition(Position? value) {
    _basedInPosition = value;
    notifyListeners();
  }

  set basedInUS(bool value) {
    _basedInUS = value;
    notifyListeners();
  }

  set canAdvance(bool value) {
    _canAdvance = value;
    notifyListeners();
  }

  set expertTrainerSince(DateTime? value) {
    _expertTrainerSince = value;
    notifyListeners();
  }

  set numLocations(String value) {
    _numLocations = value;
    notifyListeners();
  }

  set established(DateTime? value) {
    _established = value;
    notifyListeners();
  }

  set firstName(String value) {
    _firstName = value;
    notifyListeners();
  }

  set middleInitial(String value) {
    _middleInitial = value;
    notifyListeners();
  }

  set lastName(String value) {
    _lastName = value;
    notifyListeners();
  }

  set gender(String value) {
    _gender = value;
    notifyListeners();
  }

  set phone(String value) {
    _phone = value;
    notifyListeners();
  }

  set countryCode(String value) {
    _countryCode = value;
    notifyListeners();
  }

  set isoCode(String value) {
    _isoCode = value;
    notifyListeners();
  }

  set email(String value) {
    _email = value;
    notifyListeners();
  }

  set dateOfBirth(DateTime? value) {
    _dateOfBirth = value;
    notifyListeners();
  }

  set pin(String value) {
    _pin = value;
    notifyListeners();
  }

  set password(String value) {
    _password = value;
    notifyListeners();
  }

  set confirmPassword(String value) {
    _confirmPassword = value;
    notifyListeners();
  }

  set dateJoinedMura(DateTime? value) {
    _dateJoinedMura = value;
    notifyListeners();
  }

  set subSectionIndex(int value) {
    _subSectionIndex = value;
    notifyListeners();
  }

  set inputIndex(int? value) {
    _inputIndex = value;
    notifyListeners();
  }

  set validationError(String value) {
    _validationError = value;
    notifyListeners();
  }

  set topLogoFlex(SignupFlex value) {
    _topLogoFlex = value;
    notifyListeners();
  }

  set mainInputFlex(SignupFlex value) {
    _mainInputFlex = value;
    notifyListeners();
  }

  set visibleTextFieldsLength(int value) {
    _visibleTextFieldsLength = value;
    notifyListeners();
  }

  setCertificate(int index, List<Certification> value) {
    credentials.certifications = value;
    notifyListeners();
  }

  setDegree(int index, List<Degree> value) {
    credentials.degrees = value;
    notifyListeners();
  }

  setResidency(List<Residency> value) {
    credentials.residency = value;
    notifyListeners();
  }

  setFellowship(List<Fellowship> value) {
    credentials.fellowship = value;
    notifyListeners();
  }

  addGoal(Goal goal) {
    goal.id = '${DateTime.now().toUtc().forID}${_goals.length}';
    _goals.add(goal);
    notifyListeners();
  }

  updateGoal(int index, {Goal? goal}) {
    if (goal == null) {
      _goals.removeAt(index);
    } else {
      _goals[index] = goal;
    }
    notifyListeners();
  }

  addGoalSuggestion(GoalSuggestion goalSuggestion) {
    _goalSuggestions.add(goalSuggestion);
    notifyListeners();
  }

  addSubType(String subtype) {
    _subType.add(subtype);
    notifyListeners();
  }

  removeSubType(String subtype) {
    _subType.remove(subtype);
    notifyListeners();
  }

  updateGoalSuggestion(int index, {GoalSuggestion? goalSuggestion}) {
    if (goalSuggestion == null) {
      _goalSuggestions.removeAt(index);
    } else {
      _goalSuggestions[index] = goalSuggestion;
    }
    notifyListeners();
  }

  addLeader(Leader leader) {
    leaders.add(leader);
    notifyListeners();
  }

  addDisabledSubValues(String values) {
    _disabledSubValues.add(values);
    notifyListeners();
  }

  removeSub3Title(String value) {
    _sub3Titles.remove(value);
    notifyListeners();
  }

  updateLeader(int index, {Leader? leader}) {
    leader == null ? leaders.removeAt(index) : leaders[index] = leader;
    notifyListeners();
  }

  emptyCertificates() {
    credentials.certifications = [];
    notifyListeners();
  }

  emptyDegrees() {
    credentials.degrees = [];
    notifyListeners();
  }

  convertToIndividualAccount() {
    _accountType = AppConstants.individual;
    _subType = [];
    _expertTrainerSince = null;
    _numLocations = "";
    _established = null;
    leaders = [];
    _areaOfSpecialty = [];
    _title = "";
    credentials.certifications = [];
    credentials.degrees = [];
    _businessName = "";
    _abbreviatedName = "";
    _subName = "";
    _slogan = "";
    _officeAddress = "";
    notifyListeners();
  }

  String get validationError => _validationError;
  int? get inputIndex => _inputIndex;
  bool get isConsumer => !AppConstants.providerTypeNames.contains(_accountType);
  List<String> get getSub3Titles => _sub3Titles;
  List<String> get getDisabledSubTitles => _disabledSubValues;
  List<String> get sub3Titles => _sub3Titles;
  bool get noMaster => credentials.degrees == null
      ? true
      : credentials.degrees!
          .where((element) => element.fullText.contains(AppLanguage.mastersIn))
          .isEmpty;
  bool get noAssociate => credentials.degrees == null
      ? true
      : credentials.degrees!
          .where(
              (element) => element.fullText.contains(AppLanguage.associateIn))
          .isEmpty;
  bool get noCertificates =>
      credentials.certifications!.every((element) => element.fullText.isEmpty);
  bool get noDegrees =>
      credentials.degrees!.every((element) => element.fullText.isNotEmpty);
  bool get validateDegrees {
    return true;
  }

  signupIssueAlertbox(BuildContext context, String? errorMessage) {
    if (errorMessage != null) {
      AppMethods.showToast(context, message: errorMessage);
    }
  }

  String getAbbreviatedTitle(String title) {
    if (title.isEmpty) {
      return AppLanguage.noneTitle;
    }
    switch (title) {
      case AppLanguage.chefTitle:
        return AppLanguage.chefAbbreviated;
      case AppLanguage.professorTitle:
        return AppLanguage.professorAbbreviated;
      case AppLanguage.coachTitle:
        return AppLanguage.coachTitleAbbreviated;
      case AppLanguage.drTitle:
        return AppLanguage.drTitleAbbreviated;
      case AppLanguage.senseiTitle:
        return AppLanguage.senseiTitleAbbreviated;
      default:
        return AppLanguage.noneTitle;
    }
  }

  bool get hasBasicInfo {
    if (_accountType == AppConstants.business) {
      bool result = true;
      if (_subType.contains(AppConstants.institutionBusiness)) {
        result = result &&
            validateEmptiness(_abbreviatedName) == null &&
            validateEmptiness(_subName) == null;
      } else {
        result = result && validateEmptiness(_slogan) == null;
      }
      return result &&
          validateEmptiness(_businessName) == null &&
          validateEmptiness(_officeAddress) == null &&
          validateEmail(_email) == null &&
          validatePhone(_countryCode, _phone) == null;
    } else {
      return validateEmptiness(_firstName) == null &&
          validateEmptiness(_lastName) == null &&
          validateMiddleInitial(_middleInitial) == null &&
          validateEmail(_email) == null &&
          validateSex(_gender) == null &&
          validateAge(age) == null &&
          validatePhone(_countryCode, _phone) == null &&
          validatePin(_pin) == null &&
          validatePassword(_password) == null &&
          _confirmPassword == _password &&
          hasCityCountry();
    }
  }

  String get basicInfoValidation {
    if (_accountType == AppConstants.business) {
      if (_subType.contains(AppConstants.institutionBusiness)) {
        if (validateEmptiness(_abbreviatedName) != null) {
          return (AppLanguage.emptyAbbreviatedField);
        }
        if (validateEmptiness(_subName) != null) {
          return (AppLanguage.emptySubNameField);
        }
      } else {
        if (validateEmptiness(_slogan) != null) {
          return (AppLanguage.emptySloganField);
        }
      }
      if (validateEmptiness(_businessName) != null) {
        return (AppLanguage.emptyBusinessNameField);
      }
      if (validateEmptiness(_officeAddress) != null) {
        return AppLanguage.emptyoffuceField;
      }
      if (validateEmail(_email) != null) {
        return validateEmail(_email)!;
      }
      if (validatePhone(_countryCode, _phone) != null) {
        return validatePhone(_countryCode, _phone)!;
      }
    } else {
      if (validateEmptiness(_firstName) != null) {
        return (AppLanguage.emptyFirstNameField);
      }
      if (validateEmptiness(_lastName) != null) {
        return (AppLanguage.emptyLastNameField);
      }
      if (validateMiddleInitial(_middleInitial) != null) {
        return validateMiddleInitial(_middleInitial)!;
      }
      if (validateEmail(_email) != null) {
        return validateEmail(_email)!;
      }
      if (!hasCityCountry()) {
        return AppLanguage.emptyCityCountryField;
      }
      if (validateSex(_gender) != null) {
        return validateSex(_gender)!;
      }
      if (validateAge(age) != null) {
        return validateAge(age)!;
      }
      if (validatePhone(_countryCode, _phone) != null) {
        return validatePhone(_countryCode, _phone)!;
      }
      if (validatePin(_pin) != null) {
        return validatePin(_pin)!;
      }
      if (validatePassword(_password) != null) {
        return validatePassword(_password)!;
      }
      if (_confirmPassword != _password) {
        return (AppLanguage.confirmPasswordError);
      }
    }
    return "";
  }

  bool get hasAdditionalInfo {
    if (_accountType == AppConstants.business) {
      return validateNumLocation(_numLocations) == null &&
          _established != null &&
          _subType.isNotEmpty;
    } else {
      if (_title.isNotEmpty) {
        return _expertTrainerSince != null && _areaOfSpecialty.isNotEmpty;
      }
      if (_areaOfSpecialty.isNotEmpty) {
        return _expertTrainerSince != null && _areaOfSpecialty.isNotEmpty;
      }
      if (_subType.isNotEmpty) {
        return _subType.isNotEmpty &&
            (_title != AppConstants.drTitle ||
                validateEmptiness(credentials.degrees![2].fullText) == null);
      } else {
        return true;
      }
    }
  }

  String get subTypeString {
    List<String> result = [];
    for (String str in _subType) {
      switch (str) {
        case AppConstants.companyBusiness:
          result.add(AppLanguage.companyBusiness);
          break;
        case AppConstants.institutionBusiness:
          result.add(AppLanguage.institutionBusiness);
          break;
        case AppConstants.organizationBusiness:
          result.add(AppLanguage.organizationBusiness);
          break;
        case AppConstants.fitnessExpert:
          result.add(AppLanguage.fitnessExpert);
          break;
        case AppConstants.sportsPerformanceExpert:
          result.add(AppLanguage.sportsPerformanceExpert);
          break;
        case AppConstants.medicalExpert:
          result.add(AppLanguage.medicalExpert);
          break;
        case AppConstants.nutritionExpert:
          result.add(AppLanguage.nutritionExpert);
          break;
        case AppConstants.generalHealthExpert:
          result.add(AppLanguage.generalHealthExpert);
          break;
        case AppConstants.athleticTrainer:
          result.add(AppLanguage.athleticTrainer);
          break;
        case AppConstants.fitnessTrainer:
          result.add(AppLanguage.fitnessExpert);
          break;
      }
    }
    return result.join(", ");
  }

  bool get firstValidation => _accountType.isNotEmpty;
  bool get secondValidation => isConsumer ? hasBasicInfo : hasAdditionalInfo;
  bool get thirdValidation => isConsumer ? true : hasBasicInfo;
  bool get fourthValidation => true;
  bool get subSectionValidation => isConsumer ? true : _subSectionIndex == 0;

  static String? validateEmptiness(String value) =>
      value.trim().isNotEmpty ? null : AppLanguage.emptyEmailError;
  static String? validateEmail(String value) {
    final emptiness = validateEmptiness(value);
    if (emptiness != null) return emptiness;

    if (RegExp(r'\S+@\S+\.\S+').hasMatch(value)) return null;
    return AppLanguage.invalidEmailError;
  }

  String? validateSex(String value) {
    return value.trim().isNotEmpty
        ? AppConstants.sexes.contains(value.trim().toLowerCase())
        ? null
        : AppLanguage.invalidSexError
        : AppLanguage.emptySexField;
  }

  String? validateIsBachelorsDegree(BuildContext context) {
    List<String> bachelorDegreeList = [];
    if (credentials.degrees != null) {
      for (Degree degree in credentials.degrees!) {
        if (degree.fullText.contains("Bachelor's in")) {
          bachelorDegreeList.add(degree.fullText);
        }
      }
    }
    for (var element in bachelorDegreeList) {
      if (element.contains(AppLanguage.bachelorsIn) &&
          (element.length > AppLanguage.bachelorsIn.length + 1 &&
              element.length < AppLanguage.bachelorsIn.length + 3) &&
          _degreesEnabled) {
        return AppLanguage.inValidEntry;
      }
    }
    if (bachelorDegreeList.isNotEmpty &&
        !bachelorDegreeList.first.contains(AppLanguage.bachelorsIn) &&
        _degreesEnabled) {
      return AppLanguage.mustHavePreDegree;
    }
    return null;
  }

  String? validateMasterDegree(BuildContext context) {
    List<String> mastersDegreeList = [];
    if (credentials.degrees != null) {
      for (Degree degree in credentials.degrees!) {
        if (degree.fullText.contains("Master's in")) {
          mastersDegreeList.add(degree.fullText);
        }
      }
    }
    for (var element in mastersDegreeList) {
      if (element.contains(AppLanguage.mastersIn) &&
          (element.length > AppLanguage.mastersIn.length + 1 &&
              element.length < AppLanguage.mastersIn.length + 3) &&
          _degreesEnabled) {
        return AppLanguage.inValidEntry;
      }
    }
    if (!mastersDegreeList.first.contains(AppLanguage.mastersIn) &&
        _degreesEnabled) {
      return AppMethods.showToast(context,
          message: AppLanguage.mustHavePreDegree);
    }
    return null;
  }

  String? validateDoctorateDegree() {
    List<String> doctorateDegreeList = [];
    if (credentials.degrees != null) {
      for (Degree degree in credentials.degrees!) {
        if (degree.fullText.contains("Doctrate's in")) {
          doctorateDegreeList.add(degree.fullText);
        }
      }
    }
    for (var element in doctorateDegreeList) {
      if (element.contains(AppLanguage.doctorateIn) &&
          (element.length > AppLanguage.doctorateIn.length + 1 &&
              element.length < AppLanguage.doctorateIn.length + 3) &&
          _degreesEnabled) {
        return AppLanguage.inValidEntry;
      }
    }
    _disabledSubValues = [];
    if (doctorateDegreeList.isNotEmpty) {
      if (doctorateDegreeList.first.isEmpty ||
          !doctorateDegreeList.first.contains(AppLanguage.doctorateIn) ||
          (doctorateDegreeList.first.contains(AppLanguage.doctorateIn) &&
              (doctorateDegreeList.first.length ==
                  AppLanguage.doctorateIn.length + 1))) {
        addDisabledSubValues(AppConstants.drTitle);
      } else {
        _title = AppConstants.drTitle;
      }
    }
    if (noCertificates && noAssociate) {
      addDisabledSubValues(AppConstants.chefTitle);
    }
    if (noMaster) {
      addDisabledSubValues(AppConstants.professorTitle);
    }
    if (noCertificates) {
      addDisabledSubValues(AppConstants.coachTitle);
    } else if (_title != AppConstants.drTitle) {
      _title = AppConstants.coachTitle;
    }
    return null;
  }

  String? validateAge(String value) {
    final emptiness = validateEmptiness(value);
    if (emptiness != null) return AppLanguage.emptyAgeError;
    return isNumber(value)
        ? int.parse(value) >= AppConstants.minimumAge &&
                int.parse(value) <= AppConstants.maximumAge
            ? null
            : AppLanguage.invalidAgeError
        : AppLanguage.notNumError;
  }

  static String? validatePhone(String countryCode, String? value) {
    if (value == null) return AppLanguage.notNumError;
    final emptiness = validateEmptiness(value);
    if (emptiness != null) return AppLanguage.emptyPhoneError;
    bool isANumber = isNumber(value.replaceAll(RegExp(r"\s?\-?"), ""));
    if (!isANumber) return AppLanguage.notNumError;
    bool isValid = CountryUtils.validatePhoneNumber(value.replaceAll(' ', '').replaceAll('-',''), countryCode);
    return isValid ? null : AppLanguage.invalidPhoneError;
  }

  String? validatePin(String value) {
    final emptiness = validateEmptiness(value);
    if (emptiness != null) return AppLanguage.emptyPinError;
    return isNumber(value)
        ? value.length == 6
        ? null
        : AppLanguage.sixDigitsError
        : AppLanguage.notNumError;
  }

  String? validatePassword(String value) {
    final emptiness = validateEmptiness(value);
    if (emptiness != null) return AppLanguage.emptyPasswordError;
    if (value.length < AppConstants.minPasswordLength)
      return AppLanguage.shortPasswordError;
    if (!RegExp(r'^(?=.*?[A-Z])').hasMatch(value))
      return AppLanguage.noUpperCaseError;
    if (!RegExp(r'^(?=.*?[a-z])').hasMatch(value))
      return AppLanguage.noLowerCaseError;
    if (!RegExp(r'^(?=.*?[0-9])').hasMatch(value))
      return AppLanguage.noNumPasswordError;
    if (!RegExp(r'^(?=.*?[!@#\$&*~])').hasMatch(value))
      return AppLanguage.noSymbolPasswordError;
    return null;
  }

  String? validateMiddleInitial(String value) {
    if (value.isEmpty) return null;
    if (value.length > 1 || !RegExp(r'[A-Za-z]').hasMatch(value)) {
      return AppLanguage.middleInitialError;
    }
    return null;
  }

  String? validateNumLocation(String value) {
    if (_subType.contains(AppConstants.institutionBusiness)) {
      return value == "1" ? null : AppLanguage.institutionMustBe1;
    } else {
      return SignupModel.validateEmptiness(value);
    }
  }

  bool hasCityCountry() {
    if (isConsumer) {
      return validateEmptiness(_basedInCity) == null &&
          validateEmptiness(_basedInStateRegion) == null
          ? true
          : false;
    } else {
      return true;
    }
  }

  static bool isNumber(String string) {
    if (string.isEmpty) return false;

    final number = int.tryParse(string);
    if (number == null) return false;

    return true;
  }

  List<Map<String, dynamic>> get leadersList {
    List<Map<String, dynamic>> list = [];
    for (var element in leaders) {
      list.add(element.toMap());
    }
    return list;
  }

  resetModel() {
    _confirmPassword = "";
    _password = "";
    _accountType = "";
    _validationError = "";
    _inputIndex = null;
    _showNavigation = false;
    _submited = false;
    _emailAlreadyInUse = false;
    _phoneAlreadyInUse = false;
    _isEmailCodeSent = false;
    _isSmsCodeSent = false;
    _isEmailCodeVerified = false;
    _isSmsCodeVerified = false;
    _wrongEmailCodeVerified = false;
    _wrongSmsCodeVerified = false;
    _emailVerificationCode = "";
    _phoneVerificationCode = "";
    _sub3Titles = AppConstants.titles.toList();
    _subType = [];
    _disabledSubValues = [];
    _degreesEnabled = true;
    _basedInCity = "";
    _basedInStateRegion = "";
    _basedInPosition = null;
    _basedInUS = false;
    _expertTrainerSince = null;
    _numLocations = "";
    _established = null;
    leaders = [];
    _areaOfSpecialty = [];
    _title = "";
    credentials = Credentials();
    _businessName = "";
    _abbreviatedName = "";
    _subName = "";
    _slogan = "";
    _officeAddress = "";
    _firstName = "";
    _middleInitial = "";
    _lastName = "";
  }

  UserInfo get userInfo {
    return UserInfo(
        phoneNumberInfo:
            PhoneNumberInfo(phoneNumber: _phone, countryCode: _countryCode),
        phoneNumber: _infoString(_countryCode + _phone),
        email: _infoString(_email),
        subType: _subType,
        basedInCity: _infoString(_basedInCity),
        basedInStateRegion: _infoString(_basedInStateRegion),
        basedInPosition: _basedInPosition,
        basedInUS: _basedInUS,
        expertTrainerSince: _expertTrainerSince,
        numLocations: _numLocations != "" ? int.parse(_numLocations) : null,
        established: _established,
        areaOfSpecialty: _areaOfSpecialty,
        title: _infoString(_title),
        businessName: _infoString(_businessName),
        abbreviatedName: _infoString(_abbreviatedName),
        subName: _infoString(_subName),
        slogan: _infoString(_slogan),
        officeAddress: _infoString(_officeAddress),
        firstName: _infoString(_firstName),
        middleInitial: _infoString(_middleInitial),
        lastName: _infoString(_lastName),
        sex: _infoString(_gender),
        avatar: AppConstants.noTitleValue,
        userType: _infoString(_accountType),
        dateJoinedMura: dateJoinedMura,
        dateOfBirth: dateOfBirth,
        credentials: credentials);
  }

  String _infoString(String value) {
    return value.isEmpty ? AppConstants.noTitleValue : value;
  }

  int signUpFlexInt(SignupFlex flex) {
    switch (flex) {
      case SignupFlex.xsmall:
        return 1;
      case SignupFlex.small:
        return 3;
      case SignupFlex.medium:
        return 6;
      case SignupFlex.medLarge:
        return 8;
      case SignupFlex.large:
        return 10;
      default:
        return 10;
    }
  }
}

enum SignupFlex { xsmall, small, medium, medLarge, large }