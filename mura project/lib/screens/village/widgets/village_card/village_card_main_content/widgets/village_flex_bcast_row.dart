import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/widgets/dialogs/bcast_dialog.dart';
import 'package:mura/widgets/space.dart' as space;
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/icon_fill_stack.dart';

class VillageFlexBcastRow extends StatefulWidget {
  const VillageFlexBcastRow({
    super.key,
    required this.post,
    required this.isBcast,
    this.originalPost,
    this.isGrid = false,
  });

  final VillagePost post;
  final bool isBcast;
  final bool isGrid;
  final VillagePost? originalPost;

  @override
  State<VillageFlexBcastRow> createState() => _VillageFlexBcastRowState();
}

class _VillageFlexBcastRowState extends State<VillageFlexBcastRow> {
  double iconSize = 25;

  @override
  Widget build(BuildContext context) {
    VillagePost post = widget.post;
    VillagePost? originalPost = widget.originalPost;
    final userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    String fullId = post.id!.contains(AppConstants.databaseAddressDelimeter)
        ? post.id!
        : '${post.author}${AppConstants.databaseAddressDelimeter}${post.id}';
    String? originalPostFullId;
    if (originalPost != null) {
      originalPostFullId = originalPost.id!.contains(AppConstants.databaseAddressDelimeter)
          ? originalPost.id!
          : '${originalPost.author}${AppConstants.databaseAddressDelimeter}${originalPost.id}';
    }
    bool isBroadCasted = post.shares
                    .where((element) => element[AppConstants.author] == userModel.userId)
                    .isNotEmpty;
    int numFlexes = post.likes.length;
    return Container(
        margin: EdgeInsets.only(top: widget.isBcast ? Dimensions.SLIM_MARGIN : 0),
        padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
        decoration: widget.isBcast && !widget.isGrid
            ? BoxDecoration(border: Border(top: BorderSide(width: 1, color: AppColors.white)))
            : null,
        child: Row(
          mainAxisAlignment: widget.isGrid ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!widget.isGrid) ...[
              Padding(
                padding: const EdgeInsets.only(
                  left: 8.0,
                ),
                child: TextDisplay(
                  text: '$numFlexes flex${numFlexes == 1 ? "" : "es"}',
                ),
              ),
              space.Space(
                spacing: space.Spacing.ambitious,
              ),
            ],
            SizedBox(height: iconSize + 13),
            Stack(
              children: [
                if (post.likes.contains(userModel.userId))
                  _statImage(
                    imagepath: Assets.flex_selected,
                    onClick: () => _onLike(
                        post: post, userModel: userModel, fullId: fullId, database: database),
                  )
                else
                if (!widget.isGrid) _statImage(
                    imagepath: Assets.flex_unselected,
                    onClick: () =>
                        _onLike(post: post, userModel: userModel, fullId: fullId, database: database),
                  )
              ]
            ),
            if (widget.isGrid && !isBroadCasted) space.Space(),
            if (post.bCastEnabled && (!widget.isGrid || isBroadCasted)) ...[
              space.Space(spacing: widget.isGrid ? space.Spacing.small : space.Spacing.large),
              Transform.translate(
                offset: Offset(0, -3),
                child: IconFillStack(
                  selectedWidget: Transform.scale(
                    scaleY: 1,
                    scaleX: 1.55,
                    child: Icon(
                      MdiIcons.bullhorn,
                      size: iconSize - 2,
                      color: AppColors.secondaryAccent,
                    ),
                  ),
                  unselectedWidget: TappableIcon(MdiIcons.bullhornOutline,
                      size: iconSize + 13,
                      color: AppColors.deepBlue,
                      onTap: () => _onBcast(
                          post: post,
                          userModel: userModel,
                          originalPost: originalPost,
                          originalPostFullId: originalPostFullId,
                          fullId: fullId,
                          database: database)),
                  isSelected: isBroadCasted,
                  fillLeft: 7,
                  fillTop: 7.2,
                ),
              ),
            ],
            if (!widget.isGrid) space.Space(),
          ],
        ));
  }

  _onLike(
      {required VillagePost post,
      required UserModel userModel,
      required String fullId,
      required Database database}) {
    if (!post.likes.contains(userModel.userId)) {
      setState(() => post.likes.add(userModel.userId));
      database.uploadNewVillagePostLike(postId: fullId);
    } else {
      setState(() => post.likes.remove(userModel.userId));
      database.removeVillagePostLike(postId: fullId);
    }
  }

  _onBcast(
      {required VillagePost post,
      required UserModel userModel,
      required VillagePost? originalPost,
      required String? originalPostFullId,
      required String fullId,
      required Database database}) {
    if (post.shares.where((element) => element[AppConstants.author] == userModel.userId).isEmpty) {
      bcastDialog(
        context,
        title: post.originalPost != null ? originalPost!.content : post.content,
        type: BcastType.post,
        typeId: post.originalPost != null ? originalPostFullId! : fullId,
        onTap: (message) {
          final broadcast = {AppConstants.author: userModel.userId, AppConstants.content: message};
          setState(() {
            post.shares.add(broadcast);
          });
        },
      );
    }
  }

  _statImage({
    required String imagepath,
    required VoidCallback? onClick,
  }) {
    return InkWell(
      onTap: onClick,
      child: Image.asset(
        imagepath,
        height: iconSize,
        width: iconSize,
      ),
    );
  }
}
