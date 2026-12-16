import 'package:mura/miscellaneous/constants/app_constants.dart';

class SocialLinks {
  SocialLinks({
    this.website = "",
    this.linkedIn = "",
    this.instagram = "",
    this.facebook = "",
    this.wikipedia = "",
    this.twitter = "",
    this.tikTok = "",
    this.youTube = "",
  });

  String website;
  String linkedIn;
  String instagram;
  String facebook;
  String wikipedia;
  String twitter;
  String tikTok;
  String youTube;

  factory SocialLinks.fromMap(Map<String, dynamic> json, {String userId = ""}) {
    return SocialLinks(
      website: json[AppConstants.website] ?? "",
      linkedIn: json[AppConstants.linkedIn] ?? "",
      instagram: json[AppConstants.instagram] ?? "",
      facebook: json[AppConstants.facebook] ?? "",
      twitter: json[AppConstants.twitter] ?? "",
      tikTok: json[AppConstants.tikTok] ?? "",
      youTube: json[AppConstants.youTube] ?? "",
      wikipedia: json[AppConstants.wikipedia] ?? "",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.website: website,
      AppConstants.linkedIn: linkedIn,
      AppConstants.instagram: instagram,
      AppConstants.facebook: facebook,
      AppConstants.twitter: twitter,
      AppConstants.tikTok: tikTok,
      AppConstants.youTube: youTube,
      AppConstants.wikipedia: wikipedia,
    };
  }

}