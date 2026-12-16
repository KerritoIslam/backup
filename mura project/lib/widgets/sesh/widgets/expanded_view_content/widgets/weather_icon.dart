import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/unit.dart';
import 'package:mura/widgets/sesh/widgets/expanded_view_content/widgets/dropdown_divider.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/sesh/widgets/expanded_view_content/functions/get_weather_icon.dart';
import 'package:weather/weather.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'temp.dart';

class WeatherIcon extends StatefulWidget {
  const WeatherIcon(
      {super.key,
      required this.currentPosition,
      required this.seshLocation,
      required this.userModel,
      required this.isVirtual});
  final Position? currentPosition;
  final bool isVirtual;
  final Position? seshLocation;
  final UserModel userModel;

  @override
  State<WeatherIcon> createState() => _WeatherIconState();
}

class _WeatherIconState extends State<WeatherIcon> {
  late WeatherFactory wf;
  List<int> weatherCodeList = [];
  late Future weatherFuture;
  DateTime? sunrise;
  DateTime? sunset;
  String? temp;
  Unit? tempUnit;
  bool show = false;

  @override
  void initState() {
    super.initState();
    _getTempAndWeatherData();
  }

  @override
  Widget build(BuildContext context) {
    return (show)
        ? FutureBuilder(
            future: weatherFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) return LoadingIndicator();
              if (weatherCodeList.isNotEmpty) {
                double width = MediaQuery.of(context).size.width *
                    Dimensions.SESHVIEW_DD_PARTITION_WIDTH_FACTOR;
                return Row(
                  children: [_weatherIcon(width), DropDownDivider(), _temperatureSection(width)],
                );
              } else {
                return Container();
              }
            })
        : LoadingIndicator();
  }

  Widget _weatherIcon(double width) => Container(
      width: width,
      alignment: Alignment.center,
      child: getWeatherIcon(weatherCodeList, sunrise, sunset));

  Widget _temperatureSection(double width) => Container(
      width: width,
      alignment: Alignment.center,
      child: Temp(
          text:
              "${temp == null ? '' : (temp!.substring(0, temp!.indexOf('.')))}°${tempUnit?.unit.name.toUpperCase()}"));

  void _getTempAndWeatherData() {
    if (widget.seshLocation != null && widget.currentPosition != null) {
      wf = WeatherFactory(AppConstants.openWeatherAPIKey);
      weatherFuture = wf
          .currentWeatherByLocation(
              widget.isVirtual ? widget.currentPosition!.latitude : widget.seshLocation!.latitude,
              widget.isVirtual ? widget.currentPosition!.longitude : widget.seshLocation!.longitude)
          .then((Weather value) {
        weatherCodeList = [value].map((Weather e) => e.weatherConditionCode ?? -1).toList();
        sunrise = value.sunrise;
        sunset = value.sunset;
        if (value.temperature != null) {
          Temperature? temperature = value.temperature;
          if (widget.userModel.basedInUS) {
            temp = temperature?.fahrenheit!.toStringAsPrecision(3);
            tempUnit = Unit(unit: UnitType.f);
          } else {
            temp = temperature?.celsius!.toStringAsPrecision(3);
            tempUnit = Unit(unit: UnitType.c);
          }
        }
        show = true;
      });
    }
  }
}
