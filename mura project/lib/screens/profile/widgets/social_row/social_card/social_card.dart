import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/social_links.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/widgets/social_row/social_card/social_card_object.dart';

import 'functions/launch_url.dart';

class SocialCard extends StatefulWidget {
  const SocialCard(
      {super.key,
      required this.socialCardObject,
      required this.cardSize,
      required this.profileBelongsToUser,
      required this.userInfo,
      required this.onSave,
      required this.isSelected,
      required this.tabController});

  final SocialCardObject socialCardObject;
  final double cardSize;
  final bool profileBelongsToUser;
  final UserInfo userInfo;
  final Function(SocialLinks) onSave;
  final bool isSelected;
  final TabController? tabController;

  @override
  State<SocialCard> createState() => _SocialCardState();
}

class _SocialCardState extends State<SocialCard> {
  @override
  Widget build(BuildContext context) {
    return _card;
  }

  Widget get _card {
    return Container(
      height: widget.isSelected
          ? widget.cardSize - Dimensions.SLIM_MARGIN
          : widget.cardSize,
      width: widget.isSelected
          ? widget.cardSize - Dimensions.SLIM_MARGIN
          : widget.cardSize,
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.all(Radius.circular(Dimensions.HUGE_ROUNDING)),
        gradient: widget.socialCardObject.gradient
            ? LinearGradient(colors: [
                widget.socialCardObject.gradientStart!,
                widget.socialCardObject.gradientEnd!
              ])
            : null,
        color: !widget.socialCardObject.gradient
            ? widget.socialCardObject.color
            : null,
        border: widget.isSelected
            ? null
            : Border.all(
                color: AppColors.white, width: Dimensions.SMALLER_SPACE),
      ),
      child: widget.profileBelongsToUser
          ? Align(
              alignment: Alignment.center,
              child: Text(
                widget.socialCardObject.fullText[0],
                style: TextStyle(
                  color: widget.socialCardObject.textColor,
                  fontWeight: FontWeight.bold,
                ),
              ))
          : GestureDetector(
              onTap: () => launchWebViewUrl(context, url: widget.socialCardObject.link, tabController: widget.tabController),
              child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    widget.socialCardObject.fullText[0],
                    style: TextStyle(
                      color: widget.socialCardObject.textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  )),
            ),
    );
  }
}