import 'package:flutter/material.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/pages.dart';

import 'main_track.dart';

class MainTrackPage extends StatefulWidget {
  const MainTrackPage({super.key, required this.userId, required this.previousPage, this.programId, this.sesh, this.program, required this.pageController});
  
  final String previousPage;
  final String? programId;
  final String userId;
  final Sesh? sesh;
  final Program? program;
  final PageController pageController;

  @override
  State<MainTrackPage> createState() => _MainTrackPageState();
}

class _MainTrackPageState extends State<MainTrackPage> {
  @override
  Widget build(BuildContext context) {

    return BasePage(
        hasAppBar: false,
        showAppBar: false,
        child: MainTrack(
          pageController: widget.pageController,
          previousPage: widget.previousPage,
          userId: widget.userId,
          sesh: widget.sesh,
          program: widget.program,
        )
    );
  }
}