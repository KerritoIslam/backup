import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/icon_fill_stack.dart';

class StudyPublishedViewTitleDetailsHelpfulSection extends StatelessWidget {
  const StudyPublishedViewTitleDetailsHelpfulSection(
      {super.key, required this.post, required this.onTapHelpful, required this.onTapUnHelpful});

  final StudyPost post;
  final VoidCallback onTapHelpful;
  final VoidCallback onTapUnHelpful;

  @override
  Widget build(BuildContext context) {
    double imageHeight = 30;
    double imageWidth = imageHeight + 38;
    UserModel userModel = UserModel.of(context);
    bool currUserIsVideoAuthor = userModel.userId == post.author;
    bool userVotedHelpful = post.helpfulVotes!.contains(userModel.userId);
    int helpfulCount = post.helpfulVotes!.length;
    bool userVotedUnHelpful = post.unHelpfulVotes!.contains(userModel.userId);
    int unHelpfulCount = post.unHelpfulVotes!.length;
    return Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                    child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: TextDisplay(
                          text: post.title.isNotEmpty ? post.title : AppLanguage.studyTitle,
                          fontWeight: FontWeight.bold,
                          fontSize: FontSize.header,
                        ))),
                sp.Space(),
                _iconFillStack(
                    selectedImageIcon: Image.asset(
                      Assets.helpful_selected                     
                    ),
                    unselectedImageIcon: Opacity(
                      opacity: userVotedHelpful ? 1 : AppConstants.disabledOpacity,
                      child: Image.asset(
                        Assets.helpful_unselected,
                      ),
                    ),
                    label: AppLanguage.helpful,
                    onTap: () {
                      onTapHelpful();
                    },
                    isSelected: userVotedHelpful,
                    showNumValue: userVotedHelpful || (helpfulCount != 0 && currUserIsVideoAuthor),
                    numValue: helpfulCount,
                    showTextValue: false,
                    height: imageHeight,
                    width: imageWidth,
                    fillLeft: 19,
                    fillRight: 18.52,
                    fillTop: -0.2),
                sp.Space(),
                _iconFillStack(
                  selectedImageIcon: Transform.scale(
                    scaleY: 0.9995,
                    child: Transform.scale(
                      scaleY: 1,
                      child: Image.asset(
                        Assets.unhelpful_selected,
                      ),
                    ),
                  ),
                  unselectedImageIcon: Opacity(
                    opacity: userVotedUnHelpful ? 1 : AppConstants.disabledOpacity,
                    child: Image.asset(
                      Assets.unhelpful_unselected,
                      scale: 0.5,
                    ),
                  ),
                  label: AppLanguage.unhelpful,
                  onTap: () {
                    onTapUnHelpful();
                  },
                  isSelected: userVotedUnHelpful,
                  showNumValue:
                      userVotedUnHelpful || (unHelpfulCount != 0 && currUserIsVideoAuthor),
                  numValue: unHelpfulCount,
                  showTextValue: false,
                  height: imageHeight,
                  width: imageWidth,
                  fillLeft: 18.5,
                  fillRight: 18.4,
                  fillBottom: 0.3,
                ),
              ],
            ),
            TextDisplay(
              text: (post.datetime ?? DateTime.now()).formattedDate(),
              fontColor: FontColor.feint,
              fontWeight: FontWeight.bold,
            ),
            Row(children: [
              TextDisplay(
                text:
                    "${AppLanguage.cited}: ${post.citedByOthers!.length.thousandsRoundedtoHundredths}",
              ),
              if (post.views > 0)
                TextDisplay(
                  text: " | ${post.views.toString()} ${AppLanguage.readers}",
                ),
            ])
          ],
        ));
  }

  Widget _iconWithWords(
      {Widget? imageIcon,
      required String label,
      required Function onTap,
      required bool showNumValue,
      required bool showTextValue,
      int? numValue,
      String? textValue,
      required double height,
      double? width}) {
    return TappableContainer(
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          SizedBox(
            height: height,
            width: width,
            child: imageIcon,
          ),
          SizedBox(
            height: 5,
          ),
          TextDisplay(
            fontSize: FontSize.small,
            text: showNumValue && numValue != null
                ? numValue.thousandsWithCommas
                : showTextValue && textValue != null
                    ? textValue
                    : label,
            textAlign: TextAlign.center,
          )
        ]),
        onTap: () {
          onTap();
        });
  }

  Widget _iconFillStack(
      {required Widget selectedImageIcon,
      required Widget unselectedImageIcon,
      required String label,
      required Function onTap,
      required bool showNumValue,
      required bool showTextValue,
      double? fillLeft,
      double? fillRight,
      double? fillTop,
      double? fillBottom,
      int? numValue,
      // String? textValue,
      required bool isSelected,
      required double height,
      double? width}) {
    return IconFillStack(
        fillLeft: fillLeft,
        fillRight: fillRight,
        fillBottom: fillBottom,
        fillTop: fillTop,
        selectedWidget: _iconWithWords(
            imageIcon: selectedImageIcon,
            label: "",
            onTap: onTap,
            showNumValue: false,
            showTextValue: false,
            height: height,
            width: width),
        unselectedWidget: _iconWithWords(
            imageIcon: unselectedImageIcon,
            label: label,
            onTap: onTap,
            numValue: numValue,
            showNumValue: showNumValue,
            showTextValue: showTextValue,
            height: height,
            width: width),
        isSelected: isSelected);   
  }

}
