import 'dart:io';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/screens/track/pages/bcast_page.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/objects/village_post.dart';

void goToBcastPhotoOnTap(context, trackModel, {clearPage, String? seshId, String? programId}) {
  AppMethods.takeImage()
      .then((File? value) => {
        _tryBcastImage(context, clearPage, trackModel, value, seshId: seshId, programId: programId)
      });
}

void _tryBcastImage(context, clearPage, trackModel, File? value, {String? seshId, String? programId}) {
  if (value != null) {
    trackModel.bcastImage = value;
    SlidingPopUp.baseSlidingPopUp(
      context,
      BcastPage(
        onPost: clearPage,
        photo: true,
        seshId: seshId,
        programId: programId,
        isSeshOrProgramTrackingPage: true,
        bcastType: seshId != null ? BcastType.sesh : programId != null ? BcastType.program : null,
      ),
      SlidingPopUpHeight.almostFull,
    );
  }
}