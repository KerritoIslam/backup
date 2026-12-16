import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/popups/hold_down_info_popup.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

Widget goButton({
  required LatLng? initialPosition, 
  required VoidCallback onTap,
  required bool headedToLocation
}) {
    return initialPosition != null
      ? HoldDownInfoPU(
        logoTitle: AppLanguage.track,
        explanation: AppLanguage.track,
        child: TrackButton(
          text: headedToLocation ? AppLanguage.headedToLocation : AppLanguage.go,
          color: headedToLocation ? AppColors.feintDark : AppColors.mainAccent,
          onTap: () => onTap()
        ),
    ) : Container();
  }

Widget beginButton(beginTimer, timeRemaining, beginButtonText, {
  beginButtonOnTap,
  bool isActive = true,
}) {
  return HoldDownInfoPU(
    logoTitle: AppLanguage.track,
    explanation: AppLanguage.track,
    child: TrackButton(
      text: beginTimer != null && beginTimer!.isActive ? timeRemaining.toString() : beginButtonText,
      color: isActive ? AppColors.mainAccent :AppColors.disabledButton,
      onTap: () => beginButtonOnTap()
    ),
  );
}

Widget pauseStopButtons(paused, pauseButtonOnTap, stopButtonOnTap, double? space) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      TrackButton(
          text: paused? AppLanguage.resume:AppLanguage.pause,
          color: paused?AppColors.mainAccent:AppColors.pauseAccent,
          onTap: () => pauseButtonOnTap()
      ),
      Space(
        customWidth: space,
      ),
      TrackButton(
        text: AppLanguage.stop,
        color: AppColors.stopAccent,
        onTap: () => stopButtonOnTap(),
      )
    ],
  );
}

Widget bCastExitButtons({bCastRouteOnTap, bCastPhotOnTap, exitOnTap, double? space}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        TrackButton(
            icon: Icons.location_on_outlined,
            text: AppLanguage.bcast,
            color: AppColors.mainAccent,
            fontSize: FontSize.large,
            onTap: () => bCastRouteOnTap()
        ),
      Space(
        customWidth: space,
      ),
        TrackButton(
            icon: Icons.camera_alt_outlined,
            text: AppLanguage.bcast,
            color: AppColors.mainAccent,
            fontSize: FontSize.large,
            onTap: () => bCastPhotOnTap()
        ),
      Space(
        customWidth: space,
      ),
        TrackButton(
            fontSize: FontSize.large,
            text: AppLanguage.exit,
            color: AppColors.stopAccent,
            onTap: () => exitOnTap()
        )
      ],
    );
  }