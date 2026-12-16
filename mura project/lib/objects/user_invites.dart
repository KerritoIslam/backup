import 'package:mura/miscellaneous/constants/app_constants.dart';

class UserInvite {
  final String authorFirstName;
  final String authorLastName;
  final String authorId;
  final bool isMotivator;
  final DateTime createdOn;
  String relation;
  String firstName;

  String countryCode;
  String phoneNumber;

  String email;
  String note;
  
  UserInvite(
    {required this.authorFirstName,
    required this.authorLastName,
    required this.authorId,
    required this.createdOn,
    required this.isMotivator,
    this.countryCode = "",
    this.phoneNumber = "",
    this.email = "",
    this.note = "",
    this.firstName = "",
    this.relation = ""});
  
  factory UserInvite.fromMap(Map<String, dynamic> json) => UserInvite(
    authorFirstName: json[AppConstants.authorFirstName],
    authorLastName: json[AppConstants.authorLastName],
    authorId: json[AppConstants.authorId],
    createdOn: json[AppConstants.createdOn],
    isMotivator: json[AppConstants.isMotivator],
    countryCode: json[AppConstants.countryCode],
    email: json[AppConstants.email],
    firstName: json[AppConstants.firstName],
    note: json[AppConstants.note],
    phoneNumber: json[AppConstants.phoneNumber],
    relation: json[AppConstants.relation]);
  
  Map<String, dynamic> toMap() => {
      AppConstants.firstName: firstName,
      AppConstants.relation: relation,
      AppConstants.authorId: authorId,
      AppConstants.createdOn: createdOn,
      AppConstants.authorFirstName: authorFirstName,
      AppConstants.authorLastName: authorLastName,
      AppConstants.isMotivator: isMotivator,
    };

  Map<String, dynamic> toSMSInvite() => toMap()..addAll({
    AppConstants.phoneNumber: phoneNumber,
    AppConstants.countryCode: countryCode,
  });
  
  Map<String, dynamic> toEmailInvite() => toMap()..addAll({
    AppConstants.email: email,
    AppConstants.note: note,
  });
}
