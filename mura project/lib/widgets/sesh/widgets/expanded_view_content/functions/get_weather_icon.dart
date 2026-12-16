import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/assets.dart';

Widget getWeatherIcon(List<int> weatherCodeList, DateTime? sunrise, DateTime? sunset) {
  bool thunder = false;
  bool rainy = false;
  bool snowy = false;
  bool atmosphere = false;
  bool clear = false;
  bool sunnyCloudy = false;
  bool cloudy = false;
  bool dark = false;

  for (int weatherCode in weatherCodeList) {
    thunder = thunderstormList.contains(weatherCode);
    rainy = rainyList.contains(weatherCode);
    snowy = snowyList.contains(weatherCode);
    atmosphere = atmosphereList.contains(weatherCode);
    clear = clearCode == weatherCode;
    sunnyCloudy = sunnyCloudyCode == weatherCode;
    cloudy = cloudyList.contains(weatherCode);
    DateTime currTime = DateTime.now();
    if (sunset != null && sunrise != null) {
      // Check if current time is after sunset and before sunrise
      dark = (currTime.isAfter(sunset) && currTime.isBefore(sunrise.add(Duration(days: 1))));
    }
  }

  if (snowy) {
    return Image.asset(Assets.weather_snowy);
  } else if (rainy) {
    return Image.asset(Assets.weather_rainy);
  } else if (thunder) {
    return Image.asset(Assets.weather_thunder);
  } else if ((cloudy && dark) || atmosphere) {
    return Image.asset(Assets.weather_dark_cloud);
  } else if (cloudy && !dark) {
    return Image.asset(Assets.weather_blue_cloud);
  } else if (dark) {
    return Image.asset(Assets.weather_night);
  } else if (sunnyCloudy && !dark) {
    return Image.asset(Assets.weather_sunny_cloud);
  } else if (clear) {
    return Image.asset(Assets.weather_sunny);
  } else {
    return Container();
  }
}

// Weather API weather codes
List<int> thunderstormList = [for (int i = 200; i <= 232; i++) i];
List<int> rainyList = [for (int i = 300; i <= 531; i++) i];
List<int> snowyList = [for (int i = 600; i <= 622; i++) i];
List<int> atmosphereList = [for (int i = 700; i <= 781; i++) i];
int clearCode = 800;
int sunnyCloudyCode = 801;
List<int> cloudyList = [802, 803, 804];
