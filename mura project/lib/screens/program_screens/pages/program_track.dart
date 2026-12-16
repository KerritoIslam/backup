import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import '../../../miscellaneous/constants/app_constants.dart';
import '../../../models/user_model.dart';
import '../../track/pages/main_track/main_track.dart';

class ProgramTrack extends StatelessWidget {
  const ProgramTrack({super.key, required this.program, required this.pageController});

  final Program program;
  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    final UserModel userModel = UserModel.of(context);
    final bool isAuthor = program.author == userModel.userId;
    return Stack(
      children: [
        MainTrack(
          pageController: pageController,
          previousPage: AppConstants.program,
          userId: userModel.userId,
          program: program,
        ),
        if (!program.isGroup! && !program.isPlanAccepted && !isAuthor) _rightLeftSwipeDetectorLayer(),
        if (!program.isGroup! && !program.isPlanAccepted && !isAuthor) _mustReactToPlanPopUp(context)
      ],
    );
  }

  Center _mustReactToPlanPopUp(context) {
    return Center(
        child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: GlassContainer(
        height: MediaQuery.of(context).size.height * 0.42,
        width: MediaQuery.of(context).size.width * 0.93,
        rounding: BorderRadius.vertical(
            top: Radius.circular(Dimensions.CARD_ROUNDING),
            bottom: Radius.circular(Dimensions.CARD_ROUNDING)),
        // margin: EdgeInsets.all(Dimensions.LARGE_MARGIN),
        // padding: EdgeInsets.all(Dimensions.LARGE_MARGIN),
        child: Padding(
          padding: EdgeInsets.all(Dimensions.LARGE_MARGIN),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Space(
                spacing: Spacing.large,
              ),
              Space(
                spacing: Spacing.xlarge,
              ),
              TextDisplay(
                text: AppLanguage.trackPUMessageUntilPlanAccept,
                fontSize: FontSize.header,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.center,
                fontColor: FontColor.white,
              ),
              Space(spacing: Spacing.ambitious),
              Row(
                children: [
                  Expanded(
                    child: BaseButton(
                      text: AppLanguage.ok,
                      onTap: () {
                        pageController.previousPage(
                            duration: Duration(milliseconds: 400), curve: Curves.easeInOut);
                      },
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    ));
  }

  GestureDetector _rightLeftSwipeDetectorLayer() {
    return GestureDetector(
      onTap: () {},
      onPanUpdate: (details) {
        // Swiping in right direction.
        if (details.delta.dx > 0) {
          pageController.previousPage(duration: Duration(milliseconds: 400), curve: Curves.easeIn);
        }

        // Swiping in left direction.
        if (details.delta.dx < 0) {
          pageController.nextPage(duration: Duration(milliseconds: 400), curve: Curves.easeInOut);
        }
      },
    );
  }
}
