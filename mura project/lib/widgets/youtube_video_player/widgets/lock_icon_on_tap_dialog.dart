import 'package:flutter/material.dart';
import 'package:mura/objects/checklist.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/program_agenda_pu.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class VideoStudyLockIconOnTapDialog extends StatefulWidget {
  const VideoStudyLockIconOnTapDialog(
      {super.key,
      required this.checklist,
      required this.programsList,
      required this.currentUserInfo,
      required this.isStudy,
      required this.videoStudyId});

  final List<Program> programsList;
  final Checklist checklist;
  final UserInfo currentUserInfo;
  final bool isStudy;
  final String videoStudyId;

  @override
  State<VideoStudyLockIconOnTapDialog> createState() =>
      _VideoStudyLockIconOnTapDialogState();
}

class _VideoStudyLockIconOnTapDialogState
    extends State<VideoStudyLockIconOnTapDialog> {
  final Key _visibilityKey = Key(DateTime.now().forID);
  bool _showHeader = false;
  List<Program> _programList = [];

  @override
  Widget build(BuildContext context) {
    _programList = widget.programsList
        .where((prog) => (widget.isStudy ? prog.linkedStudys : prog.linkedVideos)
            .contains(widget.videoStudyId))
        .toList();
    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: Column(children: [
        if (_showHeader)
          Center(
              child: TextDisplay(
            text: AppLanguage.linkedProgram,
            fontSize: FontSize.cardTitle,
            fontWeight: FontWeight.bold,
            textAlign: TextAlign.center,
          )),
        Expanded(
            child: ListView.builder(
                shrinkWrap: true,
                itemCount: _programList.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return VisibilityDetector(
                        key: _visibilityKey,
                        onVisibilityChanged: (VisibilityInfo visibility) =>
                            _onVisibilityChanged(visibility),
                        child: TextDisplay(
                          text: AppLanguage.mustJoinProgramToViewVideo(
                              widget.isStudy
                                  ? AppLanguage.study
                                  : AppLanguage.video),
                          fontSize: FontSize.xlarge,
                          fontWeight: FontWeight.bold,
                          textAlign: TextAlign.center,
                        ));
                  }
                  int programIndex = index - 1;
                  return Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: Dimensions.SLIM_MARGIN),
                      child: Row(children: [
                        Expanded(
                            flex: 2,
                            child: TappableText(
                              text: _programList[programIndex].title,
                              fontSize: FontSize.large,
                              softWrap: true,
                              fontColor: FontColor.hyperlink,
                              decoration: TextDecoration.underline,
                              onTap: () => programAgendaSlidingPopUp(context, program: _programList[programIndex]),
                            )),
                        Expanded(
                            child: PriceButton(
                          currentUserInfo: widget.currentUserInfo,
                          program: _programList[programIndex],
                          checklist: widget.checklist,
                        ))
                      ]));
                }))
      ]),
    );
  }

  void _onVisibilityChanged(VisibilityInfo visibility) {
    if (visibility.visibleFraction == 0 && !_showHeader && mounted) {
      setState(() => _showHeader = true);
    }
    if (visibility.visibleFraction > 0 && _showHeader) {
      setState(() => _showHeader = false);
    }
  }
}
