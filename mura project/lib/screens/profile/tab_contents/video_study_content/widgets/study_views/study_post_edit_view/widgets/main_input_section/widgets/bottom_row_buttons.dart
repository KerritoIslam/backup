import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:mura/widgets/icon_fill_stack.dart';
import 'package:mura/widgets/glass_container.dart';

class StudyViewMainInputSectionBottomRowIcons extends StatelessWidget {
  const StudyViewMainInputSectionBottomRowIcons({
    super.key,
    required this.post,
    required this.isPublished,
    this.faveIconOnTap,
    this.bcastIconOnTap,
    this.reportIconOnTap,
    this.onUndo,
    this.onRedo,
  });

  final StudyPost post;
  final bool isPublished;
  final VoidCallback? faveIconOnTap;
  final VoidCallback? bcastIconOnTap;
  final VoidCallback? reportIconOnTap;
  final VoidCallback? onUndo;
  final VoidCallback? onRedo;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    bool userIsAuthor = userModel.userId != post.author;
    double iconSize = 30;
    return GlassContainer(
      height: 30,
      width: MediaQuery.of(context).size.width,
      child: Row(
        mainAxisAlignment: isPublished
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.center,
        children: [
          // if (!isPublished) ...[
          //   TappableText(
          //     text: AppLanguage.undo,
          //     onTap: onUndo,
          //   ),
          //   Space(spacing: Spacing.large),
          //   TappableText(
          //     text: AppLanguage.redo,
          //     onTap: onRedo,
          //   ),
          // ] else ...[
          if (isPublished) ...[
            if (!userIsAuthor) ...[
              Spacer(),
              IconFillStack(
                  selectedWidget: Transform.scale(
                    scaleX: 3.8,
                    scaleY: 3.1,
                    child: TappableIcon(
                      Icons.flag,
                      size: iconSize - 23,
                      color: AppColors.redAccent,
                      onTap: () => reportIconOnTap!(),
                    ),
                  ),
                  unselectedWidget: TappableIcon(
                    Icons.flag_outlined,
                    size: iconSize,
                    color: AppColors.white,
                    onTap: () => reportIconOnTap!(),
                    shadows: const [
                      Shadow(
                          color: AppColors.black,
                          blurRadius: 1.0,
                          offset: Offset(1, 1))
                    ],
                  ),
                  isSelected: post.reports!.contains(userModel.userId),
                  fillLeft: 11.5,
                  fillTop: 10.5),
            ],
            Spacer(),
            IconFillStack(
              selectedWidget: TappableIcon(
                Icons.bookmark,
                size: iconSize - 9,
                color: AppColors.spcardcolor,
                onTap: faveIconOnTap,
              ),
              unselectedWidget: TappableIcon(
                Icons.bookmark_outline,
                size: iconSize,
                color: AppColors.white,
                onTap: faveIconOnTap,
                shadows: const [
                  Shadow(
                      color: AppColors.black,
                      blurRadius: 1.0,
                      offset: Offset(1, 1))
                ],
              ),
              isSelected: post.faves!.contains(userModel.userId),
              fillLeft: 4.5,
              fillTop: 3.5,
            ),
            Spacer(),
            IconFillStack(
              selectedWidget: Transform.translate(
                offset: Offset(0, -5),
                child: Transform.scale(
                  scaleY: 1,
                  scaleX: 1.55,
                  child: Icon(
                    MdiIcons.bullhorn,
                    size: iconSize - 12,
                    color: AppColors.secondaryAccent,
                  ),
                ),
              ),
              unselectedWidget: Transform.translate(
                offset: Offset(0, -5),
                child: Icon(
                  MdiIcons.bullhornOutline,
                  size: iconSize + 3,
                  color: AppColors.white,
                  shadows: const [
                    Shadow(
                        color: AppColors.black,
                        blurRadius: 1.0,
                        offset: Offset(1, 1))
                  ],
                ),
              ),
              isSelected: post.bcasts!.contains(userModel.userId),
              fillLeft: 7,
              fillTop: 7.2,
            ),
            Spacer(),
          ]
        ],
      ),
    );
  }
}
