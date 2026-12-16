import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/track_data.dart';
import 'package:mura/objects/unit.dart';
import 'package:mura/screens/track/widgets/track_activity.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

enum BottomTrayPosition {
  off,
  bottom,
  mid,
  top
}

class TrackBottomTray extends StatelessWidget {
  const TrackBottomTray({
    super.key,
    required this.bottomTrayPosition,
    required this.onSlideUp,
    required this.onSlideDown,
    required this.onTap,
    this.seshProgram,
    this.previousPage,
    this.began,
    this.initialPosition,
    this.stopped,
    this.beginButton,
    this.pauseStopButtons,
    this.bCastExitButtons,
    this.isBcast = false,
    this.trackData,
    this.program,
    this.sesh,
    this.participants, 
    required this.userId
    });

    final BottomTrayPosition bottomTrayPosition;
    final VoidCallback onSlideUp;
    final VoidCallback onSlideDown;
    final VoidCallback onTap;
    final bool? seshProgram;
    final String? previousPage;
    final bool? began;
    final LatLng? initialPosition;
    final bool? stopped;
    final Widget? beginButton;
    final Widget? pauseStopButtons;
    final Widget? bCastExitButtons;
    final bool isBcast;
    final String userId;
    final TrackData? trackData;
    final Program? program;
    final Sesh? sesh;
    final List? participants;

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.sizeOf(context).width;
    double minSheetHeight = 0.05;
    double maxSheetHeight = 1;
    return  ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 500, maxWidth: screenWidth),
      child: DraggableScrollableSheet(
            snap: true,
            snapSizes: const [0.378],
            minChildSize: minSheetHeight,
            initialChildSize: minSheetHeight,
            maxChildSize: maxSheetHeight,
            builder: (context, ScrollController scrollController) {
              return GlassContainer(
                border: const Border(),
                rounding: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                child: TrackActivity(
                  scrollController: scrollController,
                  showAverages: seshProgram ?? false,
                  previousPage: isBcast ? null : previousPage,
                  sesh: sesh,
                  program: program,
                  isBcast: isBcast,
                  trackData: trackData,
                  participants: participants, 
                  userId: userId,
                ),
              );
            },
      ),
    );
  }
}

class UnitToggle extends StatelessWidget {
  const UnitToggle({super.key});

  @override
  Widget build(BuildContext context) {
    TrackModel trackModel = TrackModel.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TappableContainer(
          child: TextDisplay(
            text: AppLanguage.metric,
            fontColor: trackModel.metric ? FontColor.appAccent : FontColor.feint,
          ),
          onTap: () => trackModel.metric = true,
        ),
        Space(),
        TextDisplay(text: AppLanguage.pipe,),
        Space(),
        TappableContainer(
          child: TextDisplay(
            text: AppLanguage.imperial,
            fontColor: !trackModel.metric ? FontColor.appAccent : FontColor.feint,
          ),
          onTap: () => trackModel.metric = false,
        ),
        Space(spacing: Spacing.small,)
      ],
    );
  }
}

class TrackBottomTrayTexts extends StatefulWidget {
  const TrackBottomTrayTexts({super.key, this.began, this.isBcast = false, this.trackData});

  final bool? began;
  final bool isBcast;
  final TrackData? trackData;

  @override
  State<TrackBottomTrayTexts> createState() => _TrackBottomTrayTextsState();
}

class _TrackBottomTrayTextsState extends State<TrackBottomTrayTexts> {
  late TrackModel trackModel;

  @override
  Widget build(BuildContext context) {
    trackModel = TrackModel.of(context);
    ActionStep? selectedStep = widget.isBcast ? widget.trackData!.actionStep : trackModel.selectedStep;
    return Row(
      children: [
        if (widget.isBcast || (widget.began! && (!_timeDistanceActionStep(selectedStep))) || !widget.began!)
          Expanded(
              child: TrackBottomTrayTextColumn(
                  mainText: selectedStep != null ? selectedStep.action ?? "" : AppLanguage.selectAnAS,
                  subText: AppLanguage.activityTitle)
          ),
        if ((widget.isBcast || !widget.began!) && _timeDistanceActionStep(selectedStep))
          Expanded(
              child: TrackBottomTrayTextColumn(
                  mainText: selectedStep?.amount.toString() ?? "",
                  subText: selectedStep?.unit.toString() ?? "")
          ),
        if (!widget.isBcast)
          ...[
            if (widget.began! && _timeDistanceActionStep(selectedStep))
              Expanded(
                  child: TrackBottomTrayTextColumn(
                      mainText: TrackModel.timeElapsedAsString(trackModel.timeElapsed),
                      subText: AppLanguage.time)
              ),
            if (widget.began! && _timeDistanceActionStep(selectedStep))
              Expanded(
                  child: TrackBottomTrayTextColumn(
                      mainText: trackModel.metric ? trackModel.distanceMetricAsString : trackModel.distanceImperialAsString,
                      subText: trackModel.metric ? AppLanguage.distanceMetric : AppLanguage.distanceImperial)
              ),
          ]
      ],
    );
  }

  bool _timeDistanceActionStep(ActionStep? selectedStep) {
    return Unit.timeDistanceUnits.contains(selectedStep?.unit?.unit);
  }
}

class TrackBottomTrayTextColumn extends StatelessWidget {
  const TrackBottomTrayTextColumn({super.key, required this.mainText, required this.subText});

  final String mainText;
  final String subText;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN, right: Dimensions.NORMAL_MARGIN, top: Dimensions.NORMAL_MARGIN),
              child: TextDisplay(
                  text: mainText,
                  fontWeight: FontWeight.w800,
                  fontSize: FontSize.large,
                  overflow: TextOverflow.ellipsis
              ),
            )
        ),
        Expanded(
            child: TextDisplay(
                text: subText,
                fontSize: FontSize.small,
                fontWeight: FontWeight.w300
            )
        ),
      ],
    );
  }
}

