import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/social_links.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/widgets/social_row/social_card/functions/launch_url.dart';
import '../../../../miscellaneous/constants/app_constants.dart';
import '../../../../miscellaneous/constants/colors.dart';
import '../../tab_contents/main_profile_content/widgets/top_row/widgets/flag_card.dart';
import 'edit_social_link/edit_social_links_dialog.dart';
import 'social_card/social_card.dart';
import 'social_card/social_card_object.dart';

class SocialRow extends StatefulWidget {
  const SocialRow({
    super.key,
    required this.userInfo,
    required this.profileBelongsToUser,
    required this.onSave,
    required this.cardSize,
    required this.tabController,
    required this.onFlagTap,
  });

  final UserInfo userInfo;
  final bool profileBelongsToUser;
  final double cardSize;
  final Function(SocialLinks) onSave;
  final TabController? tabController;
  final VoidCallback onFlagTap;

  @override
  State<SocialRow> createState() => _SocialRowState();
}

class _SocialRowState extends State<SocialRow> {
  int pressedIndex = -1;
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) {
    List<SocialCardObject> socialCardObjects =
        SocialCardObject.socialCardObjects(widget.userInfo);

    return Expanded(
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: SizedBox(
                height: widget.cardSize,
                child: ListView.builder(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: socialCardObjects.length,
                  itemBuilder: (BuildContext context, int index) {
                    if (socialCardObjects[index].link.isEmpty &&
                        index != 0) return SizedBox.shrink();
                      return GestureDetector(
                        onTap: () {
                          if (widget.profileBelongsToUser) {
                            setState(() {
                              if (pressedIndex == index) {
                                _isVisible = !_isVisible;
                              } else {
                                pressedIndex = index;
                                _isVisible = true;
                              }
                            });
                            if (_isVisible) {
                              Future.delayed(AppConstants.reverseAction)
                                  .then((_) {
                                if (mounted) {
                                  setState(() {
                                    _isVisible = false;
                                  });
                                }
                              });
                            }
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: Dimensions.THIN_MARGIN),
                          child: _isVisible && index == pressedIndex
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.only(
                                      topLeft:
                                          Radius.circular(widget.cardSize / 2),
                                      bottomLeft:
                                          Radius.circular(widget.cardSize / 2),
                                      topRight: Radius.circular(
                                          Dimensions.SMALL_CARD_ROUNDING),
                                      bottomRight: Radius.circular(
                                          Dimensions.SMALL_CARD_ROUNDING),
                                    ),
                                  ),
                                  padding: EdgeInsets.all(
                                      Dimensions.THIN_MARGIN + 1.5),
                                  child: Row(
                                    children: [
                                      SocialCard(
                                        tabController: widget.tabController,
                                        socialCardObject:
                                            socialCardObjects[index],
                                        cardSize: widget.cardSize,
                                        profileBelongsToUser:
                                            widget.profileBelongsToUser,
                                        userInfo: widget.userInfo,
                                        onSave: widget.onSave,
                                        isSelected: true,
                                      ),
                                      SizedBox(width: Dimensions.SLIM_MARGIN),
                                      MenuButton(
                                        widget: widget,
                                        redirect: () => launchWebViewUrl(
                                            context,
                                            tabController: widget.tabController,
                                            url: socialCardObjects[index].link),
                                        icon: Icon(
                                          Icons.open_in_new,
                                          color: AppColors.white,
                                          size: 16,
                                        ),
                                        isSelected: true,
                                      ),
                                      SizedBox(
                                          width: Dimensions.SLIM_NORMAL_MARGIN),
                                      MenuButton(
                                        icon: Icon(
                                          Icons.edit_sharp,
                                          color: AppColors.white,
                                          size: 16,
                                        ),
                                        widget: widget,
                                        redirect: () =>
                                            launchEditSocialLinksDialog(context,
                                                userInfo: widget.userInfo,
                                                onSave: widget.onSave),
                                        isSelected: true,
                                      ),
                                    ],
                                  ),
                                )
                              : Opacity(
                                  opacity: _isVisible && index != pressedIndex
                                      ? AppConstants.disabledOpacity
                                      : 1.0,
                                  child: SocialCard(
                                    tabController: widget.tabController,
                                    socialCardObject: socialCardObjects[index],
                                    cardSize: widget.cardSize,
                                    profileBelongsToUser:
                                        widget.profileBelongsToUser,
                                    userInfo: widget.userInfo,
                                    onSave: widget.onSave,
                                    isSelected: false,
                                  ),
                                ),
                        ),
                      );
                  },
                ),
              ),
            ),
            if (!widget.profileBelongsToUser)
              Padding(
                padding: EdgeInsets.only(right: Dimensions.THIN_MARGIN),
                child: FlagCard(
                  cardSize: widget.cardSize,
                  onTap: widget.onFlagTap,
                ),
              ),
          ]),
    );
  }
}

class MenuButton extends StatelessWidget {
  const MenuButton({
    super.key,
    required this.icon,
    required this.widget,
    required this.redirect,
    required this.isSelected,
  });

  final Icon icon;
  final SocialRow widget;
  final void Function()? redirect;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final buttonSize = isSelected
        ? widget.cardSize - Dimensions.SLIM_NORMAL_MARGIN
        : widget.cardSize;

    return GestureDetector(
      onTap: () => redirect!(),
      child: Container(
        width: buttonSize,
        height: buttonSize,
        decoration: BoxDecoration(
          color: AppColors.blue,
          borderRadius:
              BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
          border: isSelected
              ? null
              : Border.all(
                  color: Colors.white, width: Dimensions.SMALLER_SPACE),
        ),
        child: icon,
      ),
    );
  }
}
