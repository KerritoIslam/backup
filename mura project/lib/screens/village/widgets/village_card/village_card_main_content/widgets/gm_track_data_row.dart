import 'package:flutter/material.dart';
import 'package:mura/objects/track_data.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/controllers/firebase/database.dart';


class GMTrackDataRow extends StatefulWidget {
  final TrackData trackData;
  final Map<String, String>? avgMetrics;
  final List<TrackData>? groupTrackData; // List of group members' TrackData for avg calculation
  final bool showGroupAvg;
  final bool isSeshOrProgram; // NEW
  const GMTrackDataRow({
    Key? key,
    required this.trackData,
    this.avgMetrics,
    this.groupTrackData,
    this.showGroupAvg = false,
    this.isSeshOrProgram = false,
  }) : super(key: key);

  @override
  State<GMTrackDataRow> createState() => _GMTrackDataRowState();
}

class _GMTrackDataRowState extends State<GMTrackDataRow> {
  int? selectedIndex;
  final ScrollController _scrollController = ScrollController();
  late Map<String, String> _avgMetrics;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onCardTap(int index) {
    if (selectedIndex == index) {
      setState(() {
        selectedIndex = null;
      });
      return;
    }
    setState(() {
      selectedIndex = index;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCenter(index);
    });
  }

  void _scrollToCenter(int index) {
    final cardWidth = 110.0;
    final selectedCardWidth = 180.0;
    final cardMargin = 8.0;
    final screenWidth = MediaQuery.of(context).size.width;
    final offset = (index * (cardWidth + cardMargin * 2)) + (selectedCardWidth / 2) - (screenWidth / 2);
    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Calculate group averages if needed
    _avgMetrics = widget.avgMetrics ??
      (widget.showGroupAvg && widget.groupTrackData != null && widget.groupTrackData!.isNotEmpty
        ? calculateGroupAverages(widget.groupTrackData!)
        : {});

    final metrics = [
      _TrackMetric(AppLanguage.time, _formatDuration(widget.trackData.duration), AppLanguage.timeUnit, key: 'time'),
      _TrackMetric(AppLanguage.distanceTrackCard, widget.trackData.distance.toStringAsFixed(2), AppLanguage.distanceMetricUnit, key: 'distance'),
      _TrackMetric(AppLanguage.speedTrackCard, widget.trackData.maxSpeed.toStringAsFixed(2), AppLanguage.speedMetricUnit, key: 'speed'),
      _TrackMetric(AppLanguage.elevationTrackCard, widget.trackData.maxElevation.toStringAsFixed(1), AppLanguage.elevationMetricUnit, key: 'elevation'),
      _TrackMetric(AppLanguage.paceTrackCard, widget.trackData.pace.toString(), AppLanguage.paceUnit, key: 'pace'),
      _TrackMetric(AppLanguage.calories, widget.trackData.calories.toStringAsFixed(0), AppLanguage.caloriesUnit, key: 'calories'),
    ];
    final double rowHeight = widget.isSeshOrProgram ? 110 : 95;
    final double cardHeight = widget.isSeshOrProgram ? 90 : 75;
    final double selectedCardHeight = widget.isSeshOrProgram ? 120 : 100;
    final double verticalPadding = widget.isSeshOrProgram ? 6 : 4;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: SizedBox(
        height: rowHeight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              itemCount: metrics.length,
              itemBuilder: (context, i) {
                final isSelected = selectedIndex == i;
                final labelFontSize = isSelected ? FontSize.normal : FontSize.small;
                final valueFontSize = isSelected ? FontSize.xlarge : FontSize.large;
                final unitFontSize = isSelected ? FontSize.small : FontSize.xsmall;
                final avgFontSize = isSelected ? FontSize.normal : FontSize.xsmall;
                final labelFontSizeValue = labelFontSize.fontSize;
                final valueFontSizeValue = valueFontSize.fontSize;
                final unitFontSizeValue = unitFontSize.fontSize;
                final avgFontSizeValue = avgFontSize.fontSize;
                final labelValueSpace = isSelected ? 10.0 : 2.0;
                final valueUnitSpace = isSelected ? 8.0 : 2.0;
                final unitAvgSpace = isSelected ? 8.0 : 2.0;
                const animDuration = Duration(milliseconds: 400);
                const animCurve = Curves.easeInOut;
                return AnimatedAlign(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  alignment: isSelected ? Alignment.center : Alignment.topCenter,
                  child: GestureDetector(
                    onTap: () => _onCardTap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      width: isSelected ? 180 : 110,
                      height: isSelected ? selectedCardHeight : cardHeight,
                      margin: EdgeInsets.symmetric(horizontal: 8, vertical: isSelected ? 0 : (widget.isSeshOrProgram ? 8 : 4)),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(200),
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
                        boxShadow: isSelected
                          ? [BoxShadow(color: AppColors.mainAccent.withOpacity(0.2), blurRadius: 20)]
                          : [],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: labelFontSizeValue,
                                color: FontColor.deepBlue.color,
                              ),
                              child: Text(
                                metrics[i].label.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            AnimatedContainer(
                              duration: animDuration,
                              curve: animCurve,
                              height: labelValueSpace,
                            ),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: valueFontSizeValue,
                                color: FontColor.primary.color,
                              ),
                              child: Text(
                                metrics[i].value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            AnimatedContainer(
                              duration: animDuration,
                              curve: animCurve,
                              height: valueUnitSpace,
                            ),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: unitFontSizeValue,
                                color: FontColor.unit.color,
                              ),
                              child: Text(
                                metrics[i].unit,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (widget.showGroupAvg) ...[
                              AnimatedContainer(
                                duration: animDuration,
                                curve: animCurve,
                                height: unitAvgSpace,
                              ),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeInOut,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: avgFontSizeValue,
                                  color: FontColor.primary.color,
                                ),
                                child: Text(
                                  '${AppLanguage.grpAvg} '
                                    '${_avgMetrics[metrics[i].key]?.isNotEmpty == true ? _avgMetrics[metrics[i].key] : '-'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "${twoDigits(d.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }
}

class _TrackMetric {
  final String label;
  final String value;
  final String unit;
  final String key;
  _TrackMetric(this.label, this.value, this.unit, {required this.key});
} 