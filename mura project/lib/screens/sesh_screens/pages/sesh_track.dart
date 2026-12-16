import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/track/pages/main_track/main_track.dart';

class SeshTrack extends StatelessWidget {
  const SeshTrack({super.key, required this.sesh, required this.pageController});

  final Sesh sesh;
  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    final UserModel userModel = UserModel.of(context);
    return MainTrack(
      pageController: pageController,
      previousPage: AppConstants.sesh,
      userId: userModel.userId,
      sesh: sesh,
    );
  }
}
