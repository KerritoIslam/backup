import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/user_info.dart';

class SocialCardObject {
  SocialCardObject(
      {required this.fullText,
      required this.link,
      this.color = AppColors.white,
      this.textColor = AppColors.white,
      this.gradient = false,
      this.gradientStart,
      this.gradientEnd,
      this.hintText});

  String fullText;
  String link;
  Color color;
  Color textColor;
  bool gradient = false;
  Color? gradientStart;
  Color? gradientEnd;
  String? hintText;

  static List<SocialCardObject> socialCardObjects(UserInfo userInfo) => [
        SocialCardObject(
            fullText: AppLanguage.website,
            link: userInfo.socialLinks?.website ?? "",
            color: AppColors.mainAccent,
            hintText: AppLanguage.websiteHint),
        SocialCardObject(
            fullText: AppLanguage.linkedIn,
            link: userInfo.socialLinks?.linkedIn ?? "",
            color: AppColors.linkedIn,
            hintText: AppLanguage.linkedInHint),
        SocialCardObject(
            fullText: AppLanguage.instagram,
            link: userInfo.socialLinks?.instagram ?? "",
            gradient: true,
            gradientStart: AppColors.instaStart,
            gradientEnd: AppColors.instaEnd,
            hintText: AppLanguage.instagramHint),
        SocialCardObject(
            fullText: AppLanguage.facebook,
            link: userInfo.socialLinks?.facebook ?? "",
            color: AppColors.facebook,
            hintText: AppLanguage.facebookHint),
        SocialCardObject(
            fullText: AppLanguage.wikipedia,
            link: userInfo.socialLinks?.wikipedia ?? "",
            textColor: AppColors.black,
            color: AppColors.wikipedia,
            hintText: AppLanguage.wikipediaHint),
        SocialCardObject(
            fullText: AppLanguage.twitter,
            link: userInfo.socialLinks?.twitter ?? "",
            color: AppColors.twitter,
            hintText: AppLanguage.twitterHint),
        SocialCardObject(
            fullText: AppLanguage.tikTok,
            link: userInfo.socialLinks?.tikTok ?? "",
            color: AppColors.tikTok,
            hintText: AppLanguage.tikTokHint),
        SocialCardObject(
            fullText: AppLanguage.youTube,
            link: userInfo.socialLinks?.youTube ?? "",
            color: AppColors.youTube,
            hintText: AppLanguage.youtubeHint)
      ];
}
