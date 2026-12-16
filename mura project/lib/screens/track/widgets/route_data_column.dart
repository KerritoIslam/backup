import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:intl/intl.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';

class RouteDataWidget extends StatelessWidget {
  const RouteDataWidget({super.key, required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    TrackModel trackModel = TrackModel.of(context);
    final distance = trackModel.metric
        ? trackModel.distanceMetricAsString
        : trackModel.distanceImperialAsString;
    final unit = trackModel.metric
        ? AppLanguage.distanceMetricUnit
        : AppLanguage.distanceImperialUnit;
    final textColor = isDark ? AppColors.white : AppColors.black;
    final fontColor = isDark ? FontColor.white : FontColor.black;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              buildTrackInfoColumn(
                  trackModel, distance, [unit], AppLanguage.distance, textColor,
                  fontColor: fontColor),
              SizedBox(
                width: kToolbarHeight * 1.2,
                child: Divider(
                  thickness: 2,
                  color: textColor,
                ),
              ),
              buildTrackInfoColumn(trackModel, trackModel.arrivalTime,
                  [trackModel.arrivalTimeUnit], AppLanguage.arrival, textColor,
                  fontColor: fontColor,
                  isTravel: true, onSelect: (TravelMode travelMode) {
                trackModel.travelMode = travelMode;
              }),
              SizedBox(
                height: 8,
                width: kToolbarHeight * 1.2,
                child: Divider(
                  thickness: 2,
                  color: textColor,
                ),
              ),
              buildTrackInfoColumn(
                  trackModel,
                  trackModel.travelTime,
                  fontColor: fontColor,
                  trackModel.travelTimeUnit,
                  AppLanguage.travelTime,
                  textColor),
              const SizedBox(height: 10.0),
            ],
          ),
        ),
        StreamBuilder(
          stream: Stream.periodic(Duration(seconds: 1)),
          builder: (context, snapshot) {
            DateTime now = DateTime.now();
            String hours = DateFormat('hh').format(now);
            String minutes = DateFormat('mm').format(now);
            String amPm = DateFormat('a').format(now).toLowerCase();
            int milliseconds = (now.millisecond % 1000);
            bool showColon = milliseconds >= 500;

            return Text.rich(
              TextSpan(
                text: AppLanguage.currentTime,
                children: [
                  TextSpan(
                    text: '$hours${showColon ? ':' : ' '}$minutes$amPm',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: FontSize.xxmall.fontSize,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: FontSize.xxmall.fontSize,
                color: textColor,
              ),
              maxLines: 1,
            );
          },
        ),
        const SizedBox(height: 2.0),
      ],
    );
  }
}

Widget buildTrackInfoColumn(TrackModel trackModel, String value,
    List<String> unit, String title, Color textColor,
    {bool isTravel = false, Function? onSelect, required FontColor fontColor}) {
  return SizedBox(
    height: kToolbarHeight,
    child: Column(
      children: [
        Text.rich(
          TextSpan(
            text: unit.length > 1
                ? trackModel.durationTravelTime.inHours.toString()
                : value,
            children: [
              TextSpan(
                text: unit[0],
                style: TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: FontSize.xsmall.fontSize,
                  color: textColor,
                ),
              ),
              if (unit.length > 1) ...[
                TextSpan(
                  text:
                      (trackModel.durationTravelTime.inMinutes % 60).toString(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: isTravel
                        ? FontSize.xlarge.fontSize
                        : FontSize.xlargeplus.fontSize,
                    color: textColor,
                  ),
                ),
                TextSpan(
                  text: ' ${unit[1]}',
                  style: TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: FontSize.xsmall.fontSize,
                    color: textColor,
                  ),
                ),
              ],
            ],
          ),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTravel
                ? FontSize.xlarge.fontSize
                : FontSize.xlargeplus.fontSize,
            color: textColor,
          ),
          maxLines: 1,
        ),
        const SizedBox(height: 4.0),
        TextDisplay(
          text: title,
          textAlign: TextAlign.center,
          fontWeight: FontWeight.normal,
          fontSize: FontSize.small,
          fontColor: fontColor,
        ),
      ],
    ),
  );
}
