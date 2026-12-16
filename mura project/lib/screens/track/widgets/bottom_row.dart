import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/screens/track/functions/go_to_bcast_photo.dart';
import 'package:mura/screens/track/pages/bcast_page.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/screens/track/widgets/buttons.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';

class TrackBottomRow extends StatelessWidget {
  final VoidCallback onPause;
  final VoidCallback onStop;
  final VoidCallback onBegin;
  final VoidCallback onGo;
  final void Function({bool resetMap,bool clearTrack}) onClear;
  final bool isActive;
  final bool isPaused;
  final bool isStopped;
  final bool hasBegun;
  final bool hasInitialPosition;
  final bool hasArrivedAtLocation;
  final bool isOnRoute;
  final bool isSeshOrProgram;
  final Timer? timer;
  final int remaining;
  final String beginText;
  final TrackModel trackModel;
  final String? seshId;
  final String? programId;

  const TrackBottomRow({
    super.key,
    required this.onPause,
    required this.onStop,
    required this.onBegin,
    required this.onGo,
    required this.onClear,
    required this.isActive,
    required this.isPaused,
    required this.isStopped,
    required this.hasBegun,
    required this.hasInitialPosition,
    required this.hasArrivedAtLocation,
    required this.isOnRoute,
    required this.isSeshOrProgram,
    required this.timer,
    required this.remaining,
    required this.beginText,
    required this.trackModel,
    this.seshId,
    this.programId,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double screenHeight = size.height;
    final double screenWidth = size.width;
    late final Widget child;
    if (!hasInitialPosition) {
      return const SizedBox();
    } else if (isSeshOrProgram && !hasArrivedAtLocation && !isActive) {
      child = TrackButton(
        text: isOnRoute && !trackModel.locationError ? AppLanguage.stop : AppLanguage.go,
        color: trackModel.locationError ? AppColors.feintDark: isOnRoute ? AppColors.stopAccent : AppColors.mainAccent,
        onTap: isOnRoute && !trackModel.locationError ? onStop : onGo,
      );
    } else {
      child = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!hasBegun)
            beginButton(
              timer,
              remaining,
              beginText,
              beginButtonOnTap: onBegin,
              isActive: isActive,
            ),
          if (hasBegun && !isStopped)
            pauseStopButtons(isPaused, onPause, onStop, screenWidth * .35),
          if (isStopped)
            bCastExitButtons(
              bCastRouteOnTap: () {
                SlidingPopUp.baseSlidingPopUp(
                  context,
                  BcastPage(
                    onPost: onClear,
                    photo: false,
                    seshId: seshId,
                    programId: programId,
                    isSeshOrProgramTrackingPage: true,
                    bcastType: seshId != null ? BcastType.sesh : programId != null ? BcastType.program : null,
                  ),
                  SlidingPopUpHeight.almostFull);
              },              
              bCastPhotOnTap: () => goToBcastPhotoOnTap(context, trackModel, clearPage: onClear, seshId: seshId, programId: programId),
              exitOnTap: (){
                trackModel.clearTrack();
                onClear();
              },
            ),
        ],
      );
    }
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: screenHeight / 60),
        child: child,
      ),
    );
  }
}
