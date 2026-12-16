import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/icon_buttons.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class UserCard extends StatelessWidget {
  const UserCard({
    super.key,
    this.user,
    this.onTap,
    this.deleteModeOn = false,
    this.onDelete,
  });

  final BelieverMotivator? user;
  final Function(BelieverMotivator?)? onTap;
  final bool deleteModeOn;
  final Function(String)? onDelete;

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height * .17;
    double width = MediaQuery.of(context).size.width * .22;

    return TappableContainer(
      onTap: () => onTap?.call(user),
      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: height,
            width: width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
              color: AppColors.glassColor.withOpacity(0.5),
            ),
          ),
          if (user != null) Column(
            children: [
              Avatar(
                sourceUrl: user?.avatar ?? "",
                height: height * .82,
                width: width,
                status: user?.status ?? '',
                tapDisabled: true,
              ),
              Container(
                height: height * .18,
                width: width ,
                alignment: Alignment.center,
                child: TextDisplay(
                  text: user?.titleAndNameString ?? "",
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.fade,
                  maxLines: 1,
                  softWrap: false,
                  fontSize: FontSize.small,
                )
              ),
            ],
          ),
        
          if (user?.presence ?? false)
            Positioned(
              top: height * .1,
              right: height * .05,
              child: Icon(Icons.circle, color: AppColors.activeUser),
            ),
          if (deleteModeOn)
            MuraIconButton(
              icon: Icon(Icons.cancel, color: AppColors.stopAccent),
              position: IconPosition.topLeft,
              onTap: () => onDelete?.call(user!.userId),
            )
        ],
      ),
    );
  }
}
