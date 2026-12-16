import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_image.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/verified_certified_icon.dart';

class SearchUserCard extends StatefulWidget {
  const SearchUserCard(
      {super.key,
      required this.cardUserInfo,
      required this.iconSize,
      required this.currentUsersInfo});

  final UserInfo cardUserInfo;
  final double iconSize;
  final UserInfo currentUsersInfo;

  @override
  State<SearchUserCard> createState() => _SearchUserCardState();
}

class _SearchUserCardState extends State<SearchUserCard> {
  late Database database;
  late UserModel userModel;
  bool userIsbelievingSearched = false;
  bool searchCardIsSelf = false;
  bool _pageOwnerHasPendingbelieveRequest = false;


  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);


    List<String>? cardUserbelievers = widget.cardUserInfo.believersList ?? [];
    _pageOwnerHasPendingbelieveRequest = widget.cardUserInfo.pendingbelieveRequestsReceived?.contains(widget.currentUsersInfo.userId) ?? false;
    userIsbelievingSearched = _pageOwnerHasPendingbelieveRequest || cardUserbelievers.contains(widget.currentUsersInfo.userId);
    searchCardIsSelf = widget.currentUsersInfo.userId == widget.cardUserInfo.userId;
    return GestureDetector(
        child: SectionContainer(
      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      rounding: BorderRadius.zero,
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Avatar(
                  sourceUrl: widget.cardUserInfo.avatar,
                  height: 40,
                  width: 40,
                ),
                Space(),
                TextDisplay(
                  text: widget.cardUserInfo.generateFullName(andTitle: true, andMiddleInitial: false,abbreviatedTitle: true),
                  fontSize: FontSize.xlarge,
                ),
                Space(
                  spacing: Spacing.small,
                ),
                VerifiedCertifiedIcon(userInfo: widget.cardUserInfo, iconSize: widget.iconSize * .6)
              ],
            ),
          ),
          if (!userIsbelievingSearched && !searchCardIsSelf)
            Expanded(
              child: TappableImage(
                assetPath: (widget.cardUserInfo.userNotAcceptingBelievers) ? Assets.believers_blocked : Assets.add_believers,
                height: widget.iconSize * .7,
                onTap: () => _believeIconOnTap(widget.cardUserInfo),
              ),
            )
        ],
      ),
      onTap: () => Navigation.openProfile(context, userId: widget.cardUserInfo.userId),
    ));
  }

  void _believeIconOnTap(UserInfo believeUserInfo) async {
    final BelieverMotivator userTobelieve = BelieverMotivator(
      userId: believeUserInfo.userId,
      believeTime: TimeStamp.now(),
      isChief: false,
      isMotivator: false,
      sex: believeUserInfo.sex
    );
    final BelieverMotivator thisUser = BelieverMotivator(
      userId: userModel.userId,
      believeTime: TimeStamp.now(),
      isChief: false,
      isMotivator: false,
      sex: widget.currentUsersInfo.sex
    );

    // Believing User Icon on Tap Function
    if (widget.cardUserInfo.userNotAcceptingBelievers) {
      AppMethods.showToast(context, message: AppLanguage.notAcceptingbelieversWarning);
    } else if (widget.cardUserInfo.isPrivate && !_pageOwnerHasPendingbelieveRequest) {
      widget.cardUserInfo.addPendingbelieveRequestsReceived(userModel.userId);
      database.sendbelieveRequest(
        requestedUserId: userTobelieve.userId,
        thisUserId: thisUser.userId);
      
      setState(() => userIsbelievingSearched = true);
      AppMethods.showToast(context, message: AppLanguage.believerRequestSend);
    } else {
      widget.cardUserInfo.addbeliever(userModel.userId);
      database.believeUser(userTobelieve: thisUser.toMap(), thisUser: userTobelieve.toMap());
      setState(() => userIsbelievingSearched = true);
      AppMethods.showToast(context, message: AppLanguage.believed);
    }
  }
}
