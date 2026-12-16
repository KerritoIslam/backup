import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/invitable_group.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class BelieverGroupListTile extends StatefulWidget {
  const BelieverGroupListTile({
    super.key,
    required this.title,
    required this.avatarUrl,
    required this.isSesh,
    this.trailing,
    this.group,
    this.onEditDone,
    this.isEdit = false,
    this.isGroup = false,
    this.onTapGroup,
    this.onInvite,
    this.alreadyInvited = false,
    this.isSG = false,
    this.showSGTag = false,
    this.isLoading = false,
    this.onTapTile,
  });

  final String title;
  final String avatarUrl;
  final bool isSesh;
  final InviteGroup? group;
  final Widget? trailing;
  final bool isEdit;
  final Function()? onEditDone;
  final Function()? onTapGroup;
  final Function()? onTapTile;
  final Function()? onInvite;
  final bool isGroup;
  final bool isSG;
  final bool showSGTag;
  final bool isLoading;
  final bool alreadyInvited;

  @override
  State<BelieverGroupListTile> createState() => BelieverGroupListTileState();
}

class BelieverGroupListTileState extends State<BelieverGroupListTile> {
  late bool _invited;

  @override
  void initState() {
    _invited = widget.alreadyInvited;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
      child: ListTile(
        onTap: widget.isGroup ? widget.onTapGroup : widget.onTapTile,
        contentPadding:
            EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
        title: widget.isEdit
            ? _editTitle(widget.title)
            : Row(
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.45,
                    child: TextDisplay(
                      overflow: TextOverflow.ellipsis,
                      text: widget.title,
                      fontSize: FontSize.xlarge,
                    ),
                  ),
                  Space(),
                  if (widget.showSGTag) _sgTag
                ],
              ),
        leading: widget.isGroup
            ? Transform.scale(
                scale: 0.6,
                child: Icon(
                  widget.isEdit ? Icons.edit : Icons.group,
                  size: Dimensions.SMALL_AVATAR_HEIGHT,
                  color: AppColors.feintDark,
                ))
            : SizedBox(
                height: Dimensions.SMALL_AVATAR_HEIGHT,
                width: Dimensions.SMALL_AVATAR_HEIGHT,
                child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(Dimensions.CARD_ROUNDING),
                    child: widget.avatarUrl.isEmpty
                        ? Image.asset(
                            Assets.home_profile,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            widget.avatarUrl,
                            fit: BoxFit.cover,
                          )),
              ),
        trailing: widget.trailing ?? _inviteButton,
      ),
    );
  }

  Widget get _sgTag => Card(
        elevation: 0,
        color: AppColors.mainAccent.withOpacity(0.4),
        child: Padding(
          padding: EdgeInsets.symmetric(
              vertical: Dimensions.SLIM_MARGIN,
              horizontal: Dimensions.NORMAL_MARGIN),
          child: TextDisplay(
            text: AppLanguage.sg.toUpperCase(),
            fontColor: FontColor.programTitle,
          ),
        ),
      );

  Widget _editTitle(String title) {
    return TextFormField(
      initialValue: title,
      keyboardType: TextInputType.text,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(
          horizontal: Dimensions.NORMAL_MARGIN,
        ),
      ),
      style: TextStyle(
        color: FontColor.deepBlue.color,
        fontWeight: FontWeight.bold,
        fontSize: FontSize.xlarge.fontSize,
      ),
      onFieldSubmitted: _updateGroupTitle,
    );
  }

  void _updateGroupTitle(String value) {
    if (value.isNotEmpty) {
      final userModel = UserModel.of(context);
      final database = Database(userId: userModel.userId);
      database.updateGroupTitle(widget.group!.groupId, value, widget.isSesh);
      setState(() {
        widget.group!.title = value;
      });
      widget.onEditDone?.call();
    }
  }

  Widget get _inviteButton {
    return GestureDetector(
      onTap: () {
        if (!_invited) {
          widget.onInvite?.call();
          setState(() => _invited = true);
        } else {
          AppMethods.showToast(context, message: AppLanguage.alreadyInvited);
        }
      },
      child: Container(
        height: Dimensions.INVITE_BUTTON_HEIGHT,
        width: Dimensions.INVITE_BUTTON_WIDTH,
        decoration: BoxDecoration(
          color: _invited ? AppColors.feintDark : AppColors.mainAccent,
          borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
        ),
        alignment: Alignment.center,
        child: widget.isLoading
            ? SizedBox(
                height: Dimensions.INVITE_BUTTON_HEIGHT * 0.5,
                width: Dimensions.INVITE_BUTTON_HEIGHT * 0.5,
                child: LoadingIndicator(
                  color: AppColors.white,
                ))
            : TextDisplay(
                text: _invited
                    ? (widget.isSG
                        ? AppLanguage.invitedSG
                        : AppLanguage.invited)
                    : (widget.isSG ? AppLanguage.inviteSG : AppLanguage.invite),
                fontColor: FontColor.white,
                fontWeight: FontWeight.bold,
                fontSize: FontSize.xlarge,
              ),
      ),
    );
  }
}
