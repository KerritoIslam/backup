import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geoflutterfire3/geoflutterfire3.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/gregorian_date.dart';
import 'package:mura/extensions/time_of_day.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/first_experience.dart';
import 'package:mura/objects/frequency.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/occurrence.dart';
import 'package:mura/objects/participant.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/sesh_dialog_content/sesh_dialog_content.dart';
import 'package:mura/widgets/toggle_button.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class Sesh {
  Sesh(
      {required this.seshType,
        required this.author,
        required this.title,
        required this.lowIntensity,
        required this.midIntensity,
        required this.highIntensity,
        required this.forMen,
        required this.forWomen,
        required this.minAge,
        required this.maxAge,
        this.location,
        this.address,
        this.rank = -1,
        this.isVirtual = false,
        required this.startTime,
        required this.endTime,
      this.nextOccurenceDateTime,
        required this.isRecurring,
        this.recurrenceStartDate,
        this.recurrenceEndDate,
        this.recurrenceFrequency,
        required this.recurrenceDays,
        this.recurrenceStartDateTime,
        this.recurrenceEndDateTime,
        this.focus,
        this.isOpen,
        this.purpose,
        this.eventTicketPrice,
        this.welcomeMessage,
        this.fundGoalAmount,
        this.occurrences,
        this.suggestedDonations,
        required this.participantIds,
        this.virtualLink,
        this.virtualShortenedLink,
        this.id,
        this.chatId,
        this.password,
        this.expelled}) {
    expelled = expelled ?? [];
    occurrences = occurrences ?? OccurrenceList();
  }

  String seshType; //regular, event, fundraiser
  String author;
  int rank;
  String title;
  String? virtualLink;
  String? virtualShortenedLink;
  String? password;
  bool lowIntensity;
  bool midIntensity;
  bool highIntensity;
  bool forMen;
  bool forWomen;
  int minAge;
  int maxAge;
  Position? location;
  String? address;
  bool isVirtual;
  DateTime? startTime;
  DateTime? endTime;
  bool isRecurring;
  OccurrenceList? occurrences;
  DateTime? nextOccurenceDateTime;
  DateTime? recurrenceStartDate;
  DateTime? recurrenceEndDate;
  Frequency? recurrenceFrequency;
  List<int> recurrenceDays = [];
  DateTime? recurrenceStartDateTime;
  DateTime? recurrenceEndDateTime;
  String? focus;
  bool? isOpen;
  String? purpose;
  double? eventTicketPrice;
  String? welcomeMessage;
  double? fundGoalAmount;
  List<double?>? suggestedDonations = [];
  List<String> participantIds;
  String? id;
  double? distance;
  String? chatId;
  List<String>? expelled;

  factory Sesh.fromMap(Map<String, dynamic> json) {
    final participantIdsList =
        (json[AppConstants.participantIds] ?? []) as List;
    // final tagsList = (json[AppConstants.tags] ?? []) as List;
    final recurrenceDaysList =
        (json[AppConstants.recurrenceDays] ?? []) as List;
    final suggestedDonationsList =
        (json[AppConstants.suggestedDonations] ?? []) as List;
    final loc = json[AppConstants.location] ?? {};
    final GeoPoint? point = loc[AppConstants.geopoint];
    // final recurrenceStartTimeDateJson = json[AppConstants.recurrenceStartTime];
    final occurrenceList = json[AppConstants.occurrences];
    final DateTime? recurrenceStartTimeDate =
        (json[AppConstants.recurrenceStartDateTime] as Timestamp?)?.toDate();
    final DateTime? recurrenceEndTimeDate =
        (json[AppConstants.recurrenceEndDateTime] as Timestamp?)?.toDate();
    final expelledList = (json[AppConstants.expelled] ?? []) as List;
    return Sesh(
        virtualLink: json[AppConstants.virtualLink] ?? "",
        virtualShortenedLink: json[AppConstants.virtualShortenedLink] ?? "",
        seshType: json[AppConstants.seshType] ?? "",
        author: json[AppConstants.author] ?? "",
        title: json[AppConstants.title] ?? "",
        lowIntensity: json[AppConstants.lowIntensity] ?? false,
        midIntensity: json[AppConstants.midIntensity] ?? false,
        highIntensity: json[AppConstants.highIntensity] ?? false,
        forMen: json[AppConstants.forMen] ?? false,
        forWomen: json[AppConstants.forWomen] ?? false,
        minAge: json[AppConstants.minAge] ?? 18,
        maxAge: json[AppConstants.maxAge] ?? 120,
        rank: json[AppConstants.rank] ?? -1,
        location: point != null
            ? Position(
                longitude: point.longitude,
                latitude: point.latitude,
                accuracy: 0,
                altitude: 0,
                heading: 0,
                speed: 0,
                speedAccuracy: 0,
                timestamp: DateTime.now(),
                altitudeAccuracy: 0,
                headingAccuracy: 0)
            : null,
        address: json[AppConstants.address],
        isVirtual: json[AppConstants.isVirtual] ?? false,
        startTime: DatabaseCleaningMethods.getDateTimeForFromMap(
            json[AppConstants.startTime]),
        endTime: DatabaseCleaningMethods.getDateTimeForFromMap(
            json[AppConstants.endTime]),
        nextOccurenceDateTime: DatabaseCleaningMethods.getDateTimeForFromMap(
            json[AppConstants.nextOccurrenceDateTime]),
        occurrences: occurrenceList != null
            ? OccurrenceList.fromMap(occurrenceList)
            : null,
        isRecurring: json[AppConstants.isRecurring] ?? false,
        recurrenceStartDate: DatabaseCleaningMethods.getDateTimeForFromMap(
            json[AppConstants.recurrenceStartDate]),
        recurrenceEndDate: DatabaseCleaningMethods.getDateTimeForFromMap(
            json[AppConstants.recurrenceEndDate]),
        recurrenceFrequency:
            Frequency.getFromConstant(json[AppConstants.recurrenceFrequency]),
        recurrenceDays:
            recurrenceDaysList.map((e) => e.toInt() as int).toList(),
        recurrenceStartDateTime: recurrenceStartTimeDate,
        recurrenceEndDateTime: recurrenceEndTimeDate,
        focus: json[AppConstants.focus],
        isOpen: json[AppConstants.isOpen] ?? false,
        purpose: json[AppConstants.purpose],
        eventTicketPrice: json[AppConstants.eventTicketPrice],
        welcomeMessage: json[AppConstants.welcomeMessage],
        fundGoalAmount: json[AppConstants.fundGoalAmount],
        suggestedDonations:
            suggestedDonationsList.map((e) => e?.toDouble() as double).toList(),
        participantIds: participantIdsList.map((e) => e.toString()).toList(),
        id: json[AppConstants.id],
        chatId: json[AppConstants.chatId],
        expelled: expelledList.map((e) => e.toString()).toList());
  }

  Map<String, dynamic> toMap({isNew = false}) {
    final geo = GeoFlutterFire();
    String hashedPassword(String? password) {
      if (password == null) {
        return "";
      }
      var bytes = utf8.encode(password); // Encode the password as UTF-8
      var digest = sha256.convert(bytes); // Create SHA256 hash
      return digest.toString(); // Convert digest to a hexadecimal string
    }

    return {
      AppConstants.rank: rank,
      AppConstants.password: hashedPassword(password),
      AppConstants.virtualLink: virtualLink,
      AppConstants.virtualShortenedLink: virtualShortenedLink,
      AppConstants.seshType: seshType,
      AppConstants.author: author,
      AppConstants.title: title,
      AppConstants.lowIntensity: lowIntensity,
      AppConstants.midIntensity: midIntensity,
      AppConstants.highIntensity: highIntensity,
      AppConstants.forMen: forMen,
      AppConstants.forWomen: forWomen,
      AppConstants.minAge: minAge,
      AppConstants.maxAge: maxAge,
      AppConstants.location: location != null
          ? geo
              .point(
                  latitude: location!.latitude, longitude: location!.longitude)
              .data
          : null,
      AppConstants.address: address,
      AppConstants.isVirtual: isVirtual,
      AppConstants.startTime: (isNew ? TimeStamp.now() : startTime),
      AppConstants.endTime: (isNew ? TimeStamp.now() : endTime),
      AppConstants.nextOccurrenceDateTime: nextOccurenceDateTime,
      AppConstants.isRecurring: isRecurring,
      AppConstants.recurrenceStartDate: recurrenceStartDate,
      AppConstants.recurrenceEndDate: recurrenceEndDate,
      AppConstants.recurrenceFrequency: recurrenceFrequency?.getConstant,
      AppConstants.occurrences: occurrences?.toMap(),
      AppConstants.recurrenceDays: recurrenceDays,
      AppConstants.recurrenceStartDateTime: recurrenceStartDateTime != null
          ? Timestamp.fromDate(DateTime(
          recurrenceStartDateTime!.year,
          recurrenceStartDateTime!.month,
          recurrenceStartDateTime!.day,
          recurrenceStartDateTime!.hour,
          recurrenceStartDateTime!.minute))
          : null,
      AppConstants.recurrenceEndDateTime: recurrenceEndDateTime != null
          ? Timestamp.fromDate(DateTime(
          recurrenceEndDate != null
                  ? recurrenceEndDate!.year
                  : DateTime.now().year,
          recurrenceEndDate != null
                  ? recurrenceEndDate!.month
                  : DateTime.now().month,
          recurrenceEndDate != null
                  ? recurrenceEndDate!.day
                  : DateTime.now().day,
          recurrenceEndDateTime!.hour,
          recurrenceEndDateTime!.minute))
          : null,
      AppConstants.focus: focus,
      AppConstants.isOpen: isOpen,
      AppConstants.purpose: purpose,
      AppConstants.eventTicketPrice: eventTicketPrice,
      AppConstants.welcomeMessage: welcomeMessage,
      AppConstants.fundGoalAmount: fundGoalAmount,
      AppConstants.suggestedDonations: suggestedDonations,
      AppConstants.participantIds: participantIds,
      AppConstants.id: id,
      AppConstants.chatId: chatId,
      AppConstants.expelled: expelled
    };
  }

  List<String> compare(Map<String, dynamic> otherSesh) {
    List<String> differences = [];
    String contentMessage = "";

    toMap().forEach((key, value) {
      if (value != null && value != otherSesh[key]) {
        if (key == AppConstants.isVirtual) {
          contentMessage = AppLanguage.locationWasUpdated;
        } else if (key == AppConstants.lowIntensity ||
            key == AppConstants.midIntensity ||
            key == AppConstants.highIntensity) {
          contentMessage = AppLanguage.intensityWasUpdated;
        } else if (key == AppConstants.address) {
          contentMessage = AppLanguage.locationWasUpdated;
        } else if (key == AppConstants.startTime ||
            key == AppConstants.endTime ||
            key == AppConstants.recurrenceStartTime ||
            key == AppConstants.recurrenceEndTime) {
          contentMessage = AppLanguage.timeWasUpdated;
        } else if (key == AppConstants.recurrenceStartDate ||
            key == AppConstants.recurrenceEndDate) {
          contentMessage = AppLanguage.dateWasIpdated;
        } else if (key == AppConstants.isOpen) {
          contentMessage = AppLanguage.accessWasUpdated;
        } else if (key == AppConstants.recurrenceDays) {
          List<int> sortedValue = List.from(value)..sort();
          List<int> sortedOtherValue = List.from(otherSesh[key])..sort();
          if (!listEquals(sortedValue, sortedOtherValue)) {
            contentMessage = AppLanguage.recurrenceDaysWereUpdated;
          }
        }

        if (contentMessage != "" && !differences.contains(contentMessage)) {
          differences.add(contentMessage);
        }
      }
    });

    return differences;
  }

  setDistance(Position position) {
    distance = location != null
        ? Geolocator.distanceBetween(location!.latitude, location!.longitude,
                position.latitude, position.longitude) *
            (AppConstants.metreToMileConversionFactor)
        : null;
  }

  DateTime _nextSessionStartDateTime({DateTime? now}) {
    now = now ?? DateTime.now();
    if (isRecurring) {
      if (recurrenceFrequency != null &&
          recurrenceStartDateTime != null &&
          !recurrenceEndDate!.isBefore(now) &&
          occurrences != null &&
          occurrences!.bothTimesSetDaysList.isNotEmpty) {
        if (recurrenceStartDateTime!
            .isAfter(now.subtract(Duration(minutes: 25)))) {
          return recurrenceStartDateTime!;
        }

        DateTime? ans;

        if (recurrenceFrequency!.isMonthlyOrMore) {
          var nowCopy = now;

          if (nowCopy.day <= 6 &&
              !nowCopy.isNthWeek(MonthlyOccurrenceType.firstFullWeek)) {
            while (!nowCopy.isNthWeek(MonthlyOccurrenceType.firstFullWeek)) {
              nowCopy = nowCopy.add(Duration(days: 1));
            }
          }

          while (nowCopy.isNthWeek(MonthlyOccurrenceType.firstFullWeek) &&
              !occurrences!.isWeekDayScheduled(nowCopy.weekday - 1)) {
            nowCopy = nowCopy.add(Duration(days: 1));
          }

          if (nowCopy.isNthWeek(MonthlyOccurrenceType.firstFullWeek) &&
              occurrences!.isWeekDayScheduled(nowCopy.weekday - 1)) {
            ans = nowCopy;
          }

          if (ans == null) {
            // Goto next month and find first occurrence in first full week

            var nextMonthFirstDay = DateTime(
                now.year + (now.month == 12 ? 1 : 0),
                (now.month == 12 ? 1 : now.month + 1),
                1);
            while (true) {
              if (nextMonthFirstDay
                      .isNthWeek(MonthlyOccurrenceType.firstFullWeek) &&
                  occurrences!
                      .isWeekDayScheduled(nextMonthFirstDay.weekday - 1)) {
                ans = nextMonthFirstDay;
                break;
              }
              nextMonthFirstDay = nextMonthFirstDay.add(Duration(days: 1));
            }
          }
        } else {
          // if frequency is weekly then check next dates to find next occurence
          var nowCopy = now;
          while (_isWeekScheduled(
                  recurrenceStartDateTime!, nowCopy, recurrenceFrequency!) &&
              !occurrences!.isWeekDayScheduled(nowCopy.weekday - 1)) {
            nowCopy = nowCopy.add(Duration(days: 1));
          }

          if (_isWeekScheduled(
                  recurrenceStartDateTime!, nowCopy, recurrenceFrequency!) &&
              occurrences!.isWeekDayScheduled(nowCopy.weekday - 1)) {
            ans = nowCopy;
          }

          if (ans == null) {
            var start = recurrenceStartDateTime;
            final diff = now.difference(start!);
            final diffWeeks = (diff.inDays / 7).floor();
            final weeksToAdd =
                (diffWeeks ~/ recurrenceFrequency!.occurrenceFrequency) +
                    recurrenceFrequency!.occurrenceFrequency;
            start = start.add(Duration(days: weeksToAdd * 7));
            ans = start;
          }
        }
        final nextoccurence = DateTime(
            ans.year,
            ans.month,
            ans.day,
            occurrences!
                .getOccurrenceTime(index: ans.weekday - 1, start: true)!
                .hour,
            occurrences!
                .getOccurrenceTime(index: ans.weekday - 1, start: true)!
                .minute);
        return nextoccurence;
      } else {
        return startTime ?? DateTime(DateTime.now().year);
      }
    } else {
      return startTime ?? DateTime(DateTime.now().year);
    }
  }

  bool _isWeekScheduled(DateTime start, DateTime now, Frequency frequency) {
    final diff = now.difference(start);

    final diffInWeeks = (diff.inDays / 7).floor();

    return diffInWeeks % frequency.occurrenceFrequency == 0;
  }

  String distanceString({required bool inMiles}) {
    if (distance == null) {
      return "-";
    } else {
      String formattedDistance;
      if (inMiles) {
        formattedDistance = (distance!).toStringAsFixed(1);
      } else {
        formattedDistance = (distance! * AppConstants.mileToKmConversionFactor)
            .toStringAsFixed(1);
      }
      if (formattedDistance.endsWith('.0')) {
        return formattedDistance.split('.')[0];
      } else {
        return formattedDistance;
      }
    }
  }

  String? get endInfoText {
    if (isRecurring) {
      return getInfoTextMessage(recurrenceEndDateTime!);
    } else {
      return getInfoTextMessage(endTime!);
    }
  }

  String getInfoTextMessage(DateTime end) {
    Duration timeDifference = end.difference(DateTime.now());
    if (timeDifference.inHours <= 6 && timeDifference.inHours > 3) {
      return AppLanguage.seshWillAutoDelete("6hr");
    } else if (timeDifference.inHours <= 3 && timeDifference.inMinutes > 30) {
      return AppLanguage.seshWillAutoDelete("3hr");
    } else if (timeDifference.inMinutes <= 30) {
      return AppLanguage.seshWillAutoDelete("30min");
    }
    return "";
  }

  DateTime get calenderStartTime {
    var now = DateTime.now();
    if (nextOccurenceDateTime?.add(Duration(minutes: 25)).isAfter(now) ??
        false) {
      return nextOccurenceDateTime!;
    }
    // Get The Next Occurence Date & Time of Sesh
    final nextoccurence = _nextSessionStartDateTime();
    // if The Next Occurence is past 15 min. negetive countdown and
    // 10 min delay i.e. 25 min time we will check for next occurence time.
    if (nextoccurence.add(Duration(minutes: 25)).isBefore(now)) {
      // Iterate for next 14 days and find next occurence date
      for (int day = 1; day <= 14; day++) {
        final nowDate = now.add(Duration(days: day));
        // get next occurence date for Nth date
        final tempNextOccurence = _nextSessionStartDateTime(now: nowDate);
        if (tempNextOccurence.add(Duration(minutes: 25)).isAfter(now)) {
          // if next occurence date is valid then return next date
          return tempNextOccurence;
        }
      }
      // if we cannot find the next valid date then return current date
      return nextoccurence;
    } else {
      // if next occurence date is valid then return this date
      return nextoccurence;
    }
  }

  // calculate starts
  String? get countdown {
    Duration remainingTime = calenderStartTime.difference(DateTime.now());
    // Check and format remaining time based on specific units
    if (remainingTime.inDays >= 360) {
      // Countdown in years
      int years = (remainingTime.inDays / 365).round();
      return "${years}yr";
    } else if (remainingTime.inDays > 28) {
      // Countdown in months
      int months = (remainingTime.inDays ~/ 30);
      return "${months}mo";
    } else if (remainingTime.inDays > 14) {
      // Countdown in weeks
      int weeks = remainingTime.inDays ~/ 7;
      return "${weeks}wk";
    } else if (remainingTime.inDays >= 1) {
      // Countdown in days
      int days = remainingTime.inDays;
      return "${days}dy";
    } else if (remainingTime.inHours >= 1) {
      // Countdown in hours and minutes
      int hours = remainingTime.inHours;
      int minutes = (remainingTime.inMinutes % 60);
      int milliseconds = (remainingTime.inMilliseconds % 1000);
      bool showColon = milliseconds >= 500;
      return "$hours${showColon ? ":" : " "}${minutes < 10 ? '0' : ''}$minutes";
    } else if (remainingTime.inSeconds >= 100) {
      // Countdown in minutes and seconds
      int minutes = remainingTime.inMinutes;
      int seconds = (remainingTime.inSeconds % 60);
      if (minutes == 60) {
        // Special case: when minutes reach 60, display 60:00
        return "60:00";
      } else {
        int milliseconds = (remainingTime.inMilliseconds % 1000);
        bool showColon = milliseconds >= 500;
        return "$minutes${showColon ? ":" : " "}${seconds < 10 ? '0' : ''}$seconds";
      }
    } else if (remainingTime.inSeconds >= 0) {
      // Countdown in seconds
      int seconds = remainingTime.inSeconds;
      return "${seconds}sec";
    } else if (remainingTime.inSeconds >= -99) {
      // Countdown in negative seconds
      int seconds = remainingTime.inSeconds;
      return "${seconds}sec";
    } else if (remainingTime.inSeconds > -900) {
      // Countdown in negative seconds and minutes
      int seconds = (60 - remainingTime.inSeconds % 60);
      int minutes = remainingTime.inMinutes.abs();
      int milliseconds = (remainingTime.inMilliseconds % 1000);
      bool showColon = milliseconds >= 500;
      return "-$minutes${showColon ? ":" : " "}${seconds < 10 ? '0' : ''}$seconds";
    } else {
      // You're late when countdown is over
      return "-";
    }
  }

  // handle (starts , late , started)
  String get key {
    Duration remainingTime = calenderStartTime.difference(DateTime.now());

    if (remainingTime.inSeconds >= 0) {
      return AppLanguage.starts;
    } else if (remainingTime.inSeconds > -900) {
      return AppLanguage.youAreLate;
    } else {
      // Started session
      return AppLanguage.started;
    }
  }

  String? get villagers => participantIds.length == 1
      ? AppLanguage.villager
      : participantIds.length > 1
      ? AppLanguage.villagers
      : "";

  String? get participantNumber {
    double participants = participantIds.length.toDouble();
    int firstindex = (participants / 1000000).toString().indexOf('.');
    int secondindex = (participants / 1000).toString().indexOf('.');
    if (participants >= 1000000) {
      return (secondindex != -1 &&
          firstindex + 1 < (participants / 1000000).toString().length &&
          (participants / 1000000).toString()[firstindex + 1] == '0')
          ? '${participants ~/ 1000000}M'
          : '${(participants / 1000000).toStringAsFixed(1)}M';
    } else if (participants >= 1000) {
      return (secondindex != -1 &&
          secondindex + 1 < (participants / 1000).toString().length &&
          (participants / 1000).toString()[secondindex + 1] == '0')
          ? '${participants ~/ 1000}k'
          : '${(participants / 1000).toStringAsFixed(1)}k';
    } else {
      return participants.toInt().toString();
    }
  }

  String? get duration {
    if (isRecurring) {
      final DateTime nextOccurrenceStartDateTime = calenderStartTime;
      final nextOccurrenceEndTime = occurrences!.occurrenceList!
          .firstWhere(
              (element) =>
                  element.dayOfWeek + 1 == nextOccurrenceStartDateTime.weekday,
              orElse: () =>
                  Occurrence(dayOfWeek: 0, startTime: null, endTime: null))
          .endTime;

      final nextOccurrenceEndDateTime = DateTime(
          nextOccurrenceStartDateTime.year,
          nextOccurrenceStartDateTime.month,
          nextOccurrenceStartDateTime.day,
          nextOccurrenceEndTime!.hour,
          nextOccurrenceEndTime.minute);
         return calculateSpan(
          nextOccurrenceStartDateTime, nextOccurrenceEndDateTime);
    } else {
      return calculateSpan(startTime!, endTime!);
    }
  }

  String calculateSpan(DateTime start, DateTime end) {
    Duration span;
    if (start.isAfter(end)) {
      span = start.difference(end);
    } else {
      span = end.difference(start);
    }
    if (span.inMinutes <= 60) {
      // Use minutes if the span is 60 minutes or less
      return "${span.inMinutes}min";
    } else {
      // Use hours for spans longer than 60 minutes
      final hours = span.inHours;
      return "${hours}hr";
    }
  }

  bool get hasStarted {
    //fixed date type
    final now = DateTime.now();
    final start = startTime;
    if (start == null) return false;
    if (now.isAfter(start)) return true;
    return false;
  }

  static final ToggleButtonList seshModeFilters = ToggleButtonList(list: [
    ToggleButton(
        key: AppConstants.seshModeNearest,
        text: AppLanguage.nearest,
        value: true),
    ToggleButton(
        key: AppConstants.seshModeSoonest,
        text: AppLanguage.soonest,
        value: false),
    ToggleButton(
        key: AppConstants.seshModeShortest,
        text: AppLanguage.shortest,
        value: false),
    ToggleButton(
        key: AppConstants.seshModeFolks,
        text: AppLanguage.villagers,
        value: false),
    ToggleButton(
        key: AppConstants.seshModeEvent, text: AppLanguage.event, value: false),
    ToggleButton(
        key: AppConstants.seshModeFundraiser,
        text: AppLanguage.fundraiser,
        value: false),
  ]);

  static Sesh InitializeDraft(String userId) {
    return Sesh(
      seshType: SeshType.regular.name,
      author: userId,
      title: "",
      lowIntensity: false,
      midIntensity: false,
      highIntensity: false,
      minAge: 0,
      maxAge: 120,
      forMen: false,
      forWomen: false,
      startTime: null,
      endTime: null,
      isRecurring: false,
      recurrenceDays: [],
      isVirtual: false,
      participantIds: [],
      isOpen: null,
    );
  }

  List<String> get tags {
    return focus?.split(',') ?? [];
  }

  void calculateAndSetRecurrenceStartAndEndDateTime() {
    if (recurrenceStartDate == null ||
        recurrenceEndDate == null ||
        occurrences == null ||
        occurrences!.bothTimesSetDaysList.isEmpty) return;
    recurrenceFrequency ??= Frequency.weekly;
    if (!recurrenceFrequency!.isMonthlyOrMore) {
      DateTime start = recurrenceStartDate!;

      // set recurrenceStartDateTime to actual first day of sesh occurrnece and add start time as well

      while (!occurrences!.isWeekDayScheduled(start.weekday - 1)) {
        start = start.add(Duration(days: 1));
      }
      final occurrenceStart = occurrences!.getOccurrenceTime(
          index: occurrences!.firstScheduledDay, start: true);

      // Add start time
      recurrenceStartDateTime = start.add(Duration(
          hours: occurrenceStart!.hour, minutes: occurrenceStart.minute));

      // Now to calculate recurrence end date time, add end time of last occurrence day to recurrenceEndDate if its weekday is scheduled, otherwise let it be at 00:00:00

      int differenceInWeeks =
          recurrenceEndDate!.difference(recurrenceStartDateTime!).inDays ~/ 7;
      final daysList = occurrences!.bothTimesSetDaysList;

      if (differenceInWeeks % recurrenceFrequency!.occurrenceFrequency == 0 &&
          daysList.contains(recurrenceEndDate!.weekday - 1)) {
        final occurrenceEnd = occurrences!.getOccurrenceTime(
            index: occurrences!.lastScheduledDay, start: false);
        recurrenceEndDateTime = recurrenceEndDate!.add(Duration(
            hours: occurrenceEnd!.hour, minutes: occurrenceEnd.minute));
      } else {
        recurrenceEndDateTime = DateTime(
          recurrenceEndDate!.year,
          recurrenceEndDate!.month,
          recurrenceEndDate!.day,
          0,
          0,
        );
      }
    } else {
      // In case of mothly frequency, only first full week is supposed to be scheduled

      DateTime start = recurrenceStartDate!;

      // set recurrenceStartDateTime to actual first day of sesh occurrnece and add start time as well

      while (!(start.weekday - 1 == occurrences!.firstScheduledDay &&
          start.isNthWeek(MonthlyOccurrenceType.firstFullWeek))) {
        start = start.add(Duration(days: 1));
      }

      final occurrenceStart = occurrences!.getOccurrenceTime(
          index: occurrences!.firstScheduledDay, start: true);

      // Add start time

      recurrenceStartDateTime = start.add(Duration(
          hours: occurrenceStart!.hour, minutes: occurrenceStart.minute));

      // Now to calculate recurrence end date time, add end time of last occurrence day to recurrenceEndDate if its weekday is scheduled, otherwise let it be at 00:00:00

      final dayslist = occurrences!.bothTimesSetDaysList;
      if (recurrenceEndDate!.isNthWeek(MonthlyOccurrenceType.firstFullWeek) &&
          dayslist.contains(recurrenceEndDate!.weekday - 1)) {
        final occurrenceEnd = occurrences!.getOccurrenceTime(
            index: occurrences!.lastScheduledDay, start: false);
        recurrenceEndDateTime = recurrenceEndDate!.add(Duration(
            hours: occurrenceEnd!.hour, minutes: occurrenceEnd.minute));
      } else {
        recurrenceEndDateTime = DateTime(
          recurrenceEndDate!.year,
          recurrenceEndDate!.month,
          recurrenceEndDate!.day,
          0,
          0,
        );
      }
    }
  }
}

class Program {
  Program(
      {required this.author,
      required this.title,
      required this.avatar,
      required this.lowIntensity,
      required this.midIntensity,
      required this.highIntensity,
      required this.minAge,
      required this.maxAge,
      this.rank = -1,
      this.capacity,
      this.closeWhenBegins,
      required this.forMen,
      required this.forWomen,
      this.location,
      this.address,
      this.isGroup,
      required this.isVirtual,
      required this.isOnlyVirtual,
      required this.inPerson,
      required this.inGym,
      required this.inPool,
      required this.inStudio,
      required this.isOutdoors,
      required this.isOnField,
      required this.isIndoors,
      required this.homeVisit,
      required this.onCourt,
      this.description,
      required this.focus,
      this.disclaimer,
      this.welcomeMessage,
      this.availableFrequencies,
      required this.availableDays,
      required this.availablePeriods,
      this.frequency,
      this.startDate,
      this.nextOccurenceDateTime,
      this.occurrences,
      this.goal,
      required this.pluses,
      this.originalRate,
      this.finalRate,
      this.tie,
      required this.participantIds,
      this.id,
      required this.isDraft,
      required this.linkedStudys,
      required this.linkedVideos,
      this.chatId,
      this.expelled,
      this.currentPollId,
      this.nextPollId,
      this.expiredPollsIds,
      this.specialGuest,
      this.invitedSpecialGuest,
      this.personalProgramStage,
      this.firstExperienceList,
      this.isOpen,
      this.virtualLink,
      this.virtualShortenedLink,
      this.password,
      this.personalPlanNotifId}) {
    expelled = expelled ?? [];
    expiredPollsIds = expiredPollsIds ?? [];
    availableFrequencies = availableFrequencies ?? [];
    occurrences = occurrences ?? OccurrenceList();
  }

  String? password;
  int rank;
  String? virtualLink;
  String? virtualShortenedLink;
  String author;
  String title;
  String avatar;
  bool lowIntensity;
  bool midIntensity;
  bool highIntensity;
  int minAge;
  int maxAge;
  int? capacity;
  bool? closeWhenBegins;
  bool forMen;
  bool forWomen;
  Position? location;
  String? address;
  bool? isGroup;
  bool isVirtual;
  bool isOnlyVirtual;
  bool inPerson;
  bool inGym;
  bool inPool;
  bool inStudio;
  bool isOutdoors;
  bool isOnField;
  bool isIndoors;
  bool homeVisit;
  bool onCourt;
  String? description;
  List<String> focus;
  String? disclaimer;
  String? welcomeMessage;
  List<Frequency>? availableFrequencies;
  List<int> availableDays;
  Map<String, bool> availablePeriods;
  Frequency? frequency;
  DateTime? startDate;
  DateTime? nextOccurenceDateTime;
  OccurrenceList? occurrences;
  Goal? goal;
  List<String> pluses;
  double? originalRate;
  double? finalRate;
  String? tie;
  List<String> participantIds;
  String? id;
  double? distance;
  bool isDraft;
  List<String> linkedStudys;
  List<String> linkedVideos;
  String? chatId;
  List<String>? expelled;
  String? currentPollId;
  String? nextPollId;
  List<String>? expiredPollsIds;
  String? specialGuest;
  String? invitedSpecialGuest;
  PersonalProgramStage? personalProgramStage;
  FirstExperienceList? firstExperienceList;
  bool? isOpen;
  String? personalPlanNotifId;

  // Temp storage only
  List<Participant> participants = [];
  UserInfo? authorUserInfo;
  Credentials? authorCredentials;

  factory Program.fromSnapshot(DocumentSnapshot snapshot,
      {String programId = ""}) {
    Map<String, dynamic> rawProgramData =
        DatabaseCleaningMethods.purifyDatabaseSnapshot(snapshot);
    return Program.fromMap(rawProgramData);
  }

  factory Program.fromMap(Map<String, dynamic> json) {
    Map<String, bool> availabilityMap = {};
    final Map<String, dynamic> availability =
        json[AppConstants.availablePeriods] ?? {};
    availability.forEach((key, value) => availabilityMap[key] = value as bool);
    final participantIdsList =
        (json[AppConstants.participantIds] ?? []) as List;
    final linkedStudyPostsList =
        (json[AppConstants.linkedStudyPosts] ?? []) as List;
    final linkedVideosList = (json[AppConstants.linkedVideos] ?? []) as List;
    final availableFrequenciesList =
        (json[AppConstants.availableFrequencies] ?? []) as List;
    final availableDaysList = (json[AppConstants.availableDays] ?? []) as List;
    final loc = json[AppConstants.location] ?? {};
    final GeoPoint? point = loc['geopoint'];
    final startDate = DatabaseCleaningMethods.getDateTimeForFromMap(
        json[AppConstants.startDate]);
    final occurrenceList = json[AppConstants.occurrences];
    final goalAsMap = json[AppConstants.goal];
    final focusList = (json[AppConstants.focus] ?? []) as List;
    final plusesList = (json[AppConstants.pluses] ?? []) as List;
    final expelledList = (json[AppConstants.expelled] ?? []) as List;
    final expiredPollsIdsList =
        (json[AppConstants.expiredPollsIds] ?? []) as List;
    final specialGuest = json[AppConstants.specialGuest];
    final invitedSpecialGuest = json[AppConstants.invitedSpecialGuest];
    final isOpen = json[AppConstants.isOpen];
    final isGroup =
        json[AppConstants.isGroup] ?? false;
    final firstExperienceList = json[AppConstants.isGroup] == null
        ? null
        : (json[AppConstants.firstExperienceList] != null)
        ? FirstExperienceList.fromMap(
                json[AppConstants.firstExperienceList])
        : FirstExperienceList(
                feListType: isGroup
                    ? FirstExperienceListType.group
                    : FirstExperienceListType.personal);
    return Program(
        virtualLink: json[AppConstants.virtualLink] ?? "",
        virtualShortenedLink: json[AppConstants.virtualShortenedLink] ?? "",
        author: json[AppConstants.author] ?? "",
        title: json[AppConstants.title] ?? "",
        avatar: json[AppConstants.avatar] ?? "",
        lowIntensity: json[AppConstants.lowIntensity],
        midIntensity: json[AppConstants.midIntensity],
        highIntensity: json[AppConstants.highIntensity],
        minAge: json[AppConstants.minAge],
        maxAge: json[AppConstants.maxAge],
        capacity: json[AppConstants.capacity],
        closeWhenBegins: json[AppConstants.closeWhenBegins],
        forMen: json[AppConstants.forMen],
        forWomen: json[AppConstants.forWomen],
        rank: json[AppConstants.rank] ?? -1,
        location: point != null
            ? Position(
                longitude: point.longitude,
                latitude: point.latitude,
                accuracy: 0,
                altitude: 0,
                heading: 0,
                speed: 0,
                speedAccuracy: 0,
                timestamp: DateTime.now(),
                altitudeAccuracy: 0,
                headingAccuracy: 0)
            : null,
        address: json[AppConstants.address],
        isGroup: isGroup,
        isVirtual: json[AppConstants.isVirtual] ?? false,
        isOnlyVirtual: json[AppConstants.isOnlyVirtual] ?? false,
        inPerson: json[AppConstants.inPerson] ?? false,
        inGym: json[AppConstants.inGym] ?? false,
        inPool: json[AppConstants.inPool] ?? false,
        inStudio: json[AppConstants.inStudio] ?? false,
        isOutdoors: json[AppConstants.isOutdoors] ?? false,
        isOnField: json[AppConstants.isOnField] ?? false,
        isIndoors: json[AppConstants.isIndoors] ?? false,
        homeVisit: json[AppConstants.homeVisit] ?? false,
        onCourt: json[AppConstants.onCourt] ?? false,
        description: json[AppConstants.description] ?? "",
        focus: focusList.map((e) => e.toString()).toList(),
        disclaimer: json[AppConstants.disclaimer] ?? "",
        welcomeMessage: json[AppConstants.welcomeMessage] ?? "",
        availableFrequencies: availableFrequenciesList
            .map((e) =>
                e is String ? Frequency.getFromConstant(e)! : e as Frequency)
            .toList(),
        availableDays: availableDaysList.map((e) => e.toInt() as int).toList(),
        availablePeriods: availabilityMap,
        frequency: Frequency.getFromConstant(json[AppConstants.frequency]),
        startDate: startDate,
        nextOccurenceDateTime: DatabaseCleaningMethods.getDateTimeForFromMap(
            json[AppConstants.nextOccurrenceDateTime]),
        occurrences: occurrenceList != null
            ? OccurrenceList.fromMap(occurrenceList)
            : null,
        goal: goalAsMap != null
            ? Goal.fromMap(goalAsMap as Map<String, dynamic>)
            : null,
        pluses: plusesList.map((e) => e.toString()).toList(),
        originalRate: json[AppConstants.originalRate]?.toDouble(),
        finalRate: json[AppConstants.finalRate]?.toDouble(),
        tie: json[AppConstants.tie] ?? "",
        participantIds: participantIdsList.map((e) => e.toString()).toList(),
        id: json[AppConstants.id],
        isDraft: json[AppConstants.isDraft] ?? false,
        linkedStudys: linkedStudyPostsList.map((e) => e.toString()).toList(),
        linkedVideos: linkedVideosList.map((e) => e.toString()).toList(),
        chatId: json[AppConstants.chatId],
        expelled: expelledList.map((e) => e.toString()).toList(),
        currentPollId: json[AppConstants.currentPollId],
        nextPollId: json[AppConstants.nextPollId],
        expiredPollsIds: expiredPollsIdsList.map((e) => e.toString()).toList(),
        specialGuest: specialGuest is List ? "" : specialGuest,
        invitedSpecialGuest:
            invitedSpecialGuest is List ? "" : invitedSpecialGuest,
        personalProgramStage:
            PersonalProgramStageExtension.getPersonalProgramStageFromName(
          json[AppConstants.personalProgramStage],
        ),
        isOpen: isOpen,
        firstExperienceList: firstExperienceList,
        personalPlanNotifId: json[AppConstants.personalPlanNotifId]);
    // ...removed debug print...
  }

  Map<String, dynamic> toMap({isNew = false}) {
    final geo = GeoFlutterFire();
    String hashedPassword(String? password) {
      if (password == null) {
        return "";
      }
      var bytes = utf8.encode(password); // Encode the password as UTF-8
      var digest = sha256.convert(bytes); // Create SHA256 hash
      return digest.toString(); // Convert digest to a hexadecimal string
    }

    return {
      AppConstants.rank: rank,
      AppConstants.password: hashedPassword(password),
      AppConstants.virtualLink: virtualLink,
      AppConstants.virtualShortenedLink: virtualShortenedLink,
      AppConstants.author: author,
      AppConstants.title: title,
      AppConstants.avatar: avatar,
      AppConstants.lowIntensity: lowIntensity,
      AppConstants.midIntensity: midIntensity,
      AppConstants.highIntensity: highIntensity,
      AppConstants.minAge: minAge,
      AppConstants.maxAge: maxAge,
      AppConstants.capacity: capacity,
      AppConstants.closeWhenBegins: closeWhenBegins,
      AppConstants.forMen: forMen,
      AppConstants.forWomen: forWomen,
      AppConstants.location: location != null
          ? geo
              .point(
                  latitude: location!.latitude, longitude: location!.longitude)
              .data
          : null,
      AppConstants.address: address,
      AppConstants.isGroup: isGroup,
      AppConstants.isVirtual: isVirtual,
      AppConstants.isOnlyVirtual: isOnlyVirtual,
      AppConstants.inPerson: inPerson,
      AppConstants.inGym: inGym,
      AppConstants.inPool: inPool,
      AppConstants.inStudio: inStudio,
      AppConstants.isOutdoors: isOutdoors,
      AppConstants.isOnField: isOnField,
      AppConstants.isIndoors: isIndoors,
      AppConstants.homeVisit: homeVisit,
      AppConstants.onCourt: onCourt,
      AppConstants.description: description,
      AppConstants.focus: focus,
      AppConstants.disclaimer: disclaimer,
      AppConstants.welcomeMessage: welcomeMessage,
      AppConstants.availableFrequencies:
          availableFrequencies?.map((e) => e.getConstant).toList(),
      AppConstants.availableDays: availableDays,
      AppConstants.availablePeriods: availablePeriods,
      AppConstants.frequency: frequency?.getConstant,
      AppConstants.startDate: startDate,
      AppConstants.nextOccurrenceDateTime: nextOccurenceDateTime,
      AppConstants.occurrences: occurrences?.toMap(),
      AppConstants.goal: goal?.toMap(),
      AppConstants.pluses: pluses,
      AppConstants.originalRate: originalRate,
      AppConstants.finalRate: finalRate,
      AppConstants.tie: tie,
      AppConstants.participantIds: participantIds,
      AppConstants.id: id,
      AppConstants.isDraft: isDraft,
      AppConstants.linkedStudyPosts: linkedStudys,
      AppConstants.linkedVideos: linkedVideos,
      AppConstants.chatId: chatId,
      AppConstants.expelled: expelled,
      AppConstants.currentPollId: currentPollId,
      AppConstants.nextPollId: nextPollId,
      AppConstants.expiredPollsIds: expiredPollsIds,
      AppConstants.specialGuest: specialGuest,
      AppConstants.invitedSpecialGuest: invitedSpecialGuest,
      AppConstants.personalProgramStage: personalProgramStage?.name,
      AppConstants.isOpen: isOpen,
      AppConstants.firstExperienceList: firstExperienceList?.toMap(),
      AppConstants.personalPlanNotifId: personalPlanNotifId
    };
  }

  Program copy() => Program.fromMap(toMap());

  DeletedProgram toDeletedProgram() =>
      DeletedProgram(deleteDate: DateTime.now().toUtc(), program: this);

  setDistance(Position position) {
    distance = location != null
        ? Geolocator.distanceBetween(location!.latitude, location!.longitude,
                position.latitude, position.longitude) *
            (0.000621371)
        : null;
  }

  String distanceString({required bool inMiles}) {
    if (distance == null) {
      return "-";
    } else {
      String formattedDistance;
      if (inMiles) {
        formattedDistance = (distance!).toStringAsFixed(1);
      } else {
        formattedDistance = (distance! * AppConstants.mileToKmConversionFactor)
            .toStringAsFixed(1);
      }
      if (formattedDistance.endsWith('.0')) {
        return formattedDistance.split('.')[0];
      } else {
        return formattedDistance;
      }
    }
  }

  // Returns yes if start date has passed
  bool get hasStarted {
    final now = DateTime.now();
    DateTime? start;
    if (startDate != null) {
      start = DateTime(
          startDate!.year, startDate!.month, startDate!.day, 0, 1); // 12:01
    }
    if (start == null) return false;
    if (now.isAfter(start)) return true;
    return false;
  }

  bool userIsInvitedSG(String userId) => invitedSpecialGuest == userId;

  bool userIsSG(String userId) => specialGuest == userId;

  bool userIsParticipant(String userId) => participantIds.contains(userId);

  bool userIsInvitedParticipantSG(String userId) =>
      userIsInvitedSG(userId) || userIsSG(userId) || userIsParticipant(userId);

  bool userIsParticipantAuthor(String userId) =>
      userId == author || userIsParticipant(userId);

  bool get planHasBeenSet {
    if (personalProgramStage != null) {
      switch (personalProgramStage!) {
        case PersonalProgramStage.noClient:
        case PersonalProgramStage.newClient:
        case PersonalProgramStage.awaitingFDUpdate:
          return false;
        case PersonalProgramStage.planSentToClient:
        case PersonalProgramStage.planAccepted:
        case PersonalProgramStage.planDeclined:
          return true;
      }
    }
    return false;
  }

  void resetPersonalProgram() {
    personalProgramStage = PersonalProgramStage.noClient;
    frequency = null;
    occurrences = OccurrenceList();
    startDate = null;
    goal = Goal(title: AppLanguage.draftGoalTitle);
    finalRate = null;
  }

  void resetForDuplication(UserModel userModel) {
    isDraft = true;
    chatId = null;
    participantIds = [];
    firstExperienceList = null;
    expelled = [];
    currentPollId = null;
    nextPollId = null;
    expiredPollsIds = [];
    specialGuest = null;
    invitedSpecialGuest = null;
    id = getProgramId(userModel);
    tie = null;
    avatar = "";
    originalRate = null;
    finalRate = null;
  }

  double? get hrsPerDay => occurrences!.getHrsPerDay;

  bool get hasRate => finalRate != null || originalRate != null;

  DateTime nextOccurrenceStartTime() {
    if (nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true) {
      return _nextOccurrenceTime(start: true);
    }
    return nextOccurenceDateTime!;
  }

  DateTime nextOccurrenceEndTime() => _nextOccurrenceTime(start: false);

  DateTime? get firstOccurenceEndTime {
    final occurence = occurrences?.occurrenceList
        ?.where((occur) => occur.hasValidStartAndEndtime);
    if (occurence?.isNotEmpty ?? false) {
      final endTime = occurence?.first.endTime;
      final startdate = startDate;
      if (endTime == null || startDate == null) {
        return null;
      }
      return DateTime(startdate!.year, startdate.month, startdate.day,
          endTime.hour, endTime.minute);
    }
    return null;
  }

  String get nextOccurenceDatestring {
    DateTime now = DateTime.now();
    if (startDate != null && frequency != null && occurrences!.isNotEmpty) {
      DateTime occurenceDate = nextOccurrenceStartTime();

      Duration difference = occurenceDate.difference(now);

      if (occurenceDate.isSameDay(now) || difference.inHours < 1) {
        return 'Today';
      } else if (occurenceDate.day == now.day + 1 ||
          (difference.inDays <= 1 && difference.inHours >= 1)) {
        return 'Tomorrow';
      }
      if (difference.inDays > 7) {
        return "on ${occurenceDate.monthName} ${occurenceDate.day}";
      } else if (difference.inDays >= 2 && difference.inDays <= 7) {
        return "in ${difference.inDays}dy";
      }
      return "on ${occurenceDate.monthName} ${occurenceDate.day}";
    } else {
      return "on - -";
    }
  }

  String get nextOccurenceTimeString {
    DateTime nextOccurenceDateTime = nextOccurrenceStartTime();
    var now = DateTime.now();
    Duration difference = nextOccurenceDateTime.difference(now);

    if (difference.inHours >= 1 && difference.inHours < 24) {
      return "${difference.inHours} : ${difference.inMinutes % 60}";
    } else if (difference.inMinutes >= 1 && difference.inMinutes <= 60) {
      return "${difference.inMinutes} : ${difference.inSeconds % 60}";
    } else if (difference.inSeconds >= 0 && difference.inSeconds < 60) {
      return '${difference.inSeconds % 60} sec';
    } else if (difference.isNegative) {
      if (difference.inMinutes < 0 && difference.inMinutes > -15) {
        return "You're late ${difference.inMinutes} : ${-difference.inSeconds % 60}";
      } else if (difference.inSeconds <= 0 && difference.inSeconds > -60) {
        return "You're late ${difference.inSeconds} sec";
      } else {
        return "You're late -";
      }
    }
    if (startDate != null && frequency != null && occurrences!.isNotEmpty) {
      Occurrence nextOccurrence = _getNextOccurrenceObject(now: DateTime.now());
      return "${nextOccurrence.startTime?.toFormattedString} - ${nextOccurrence.endTime?.toFormattedString}";
    }
    return '-';
  }

  DateTime _nextOccurrenceTime({required bool start, DateTime? now}) {
    now = now ?? DateTime.now();
    if (startDate != null && frequency != null && occurrences!.isNotEmpty) {
      DateTime nextOccurrenceDay = _getNextOccurrenceDay(now: now);
      Occurrence nextOccurrence = _getNextOccurrenceObject(now: now);
      // Add 1 because program days are 0 indexed but DateTime weekday is 1 indexed
      final daysToAdd =
          (nextOccurrence.dayOfWeek + 1) - nextOccurrenceDay.weekday;
      nextOccurrenceDay = nextOccurrenceDay.add(Duration(days: daysToAdd));

      // Combine the date and time of the next occurrence
      DateTime nextOccurrenceDateTime = DateTime(
          nextOccurrenceDay.year,
          nextOccurrenceDay.month,
          nextOccurrenceDay.day,
          nextOccurrence.startTime!.hour,
          nextOccurrence.startTime!.minute);
      // if start date is valid i.e. after 15 min negative and 10 min delay
      if (nextOccurrenceDateTime.add(Duration(minutes: 25)).isAfter(now)) {
        // return current occurence dateTime
        return start
            ? nextOccurrenceDateTime
            : DateTime(
                nextOccurrenceDay.year,
                nextOccurrenceDay.month,
                nextOccurrenceDay.day,
                nextOccurrence.endTime!.hour,
                nextOccurrence.endTime!.minute);
      } else {
        // if current date time is not valid then check for next 14 days to find next valid occurence
        for (int day = 1; day <= 14; day++) {
          var dateTimeNow = now.add(Duration(days: day));
          DateTime nextOccurrenceDay = _getNextOccurrenceDay(now: dateTimeNow);
          Occurrence nextOccurrence =
              _getNextOccurrenceObject(now: dateTimeNow);
          final daysToAdd =
              (nextOccurrence.dayOfWeek + 1) - nextOccurrenceDay.weekday;

          final nextOccurrenceDateTime = DateTime(
              nextOccurrenceDay.year,
              nextOccurrenceDay.month,
              nextOccurrenceDay.day + daysToAdd,
              nextOccurrence.startTime!.hour,
              nextOccurrence.startTime!.minute);
          // check if occurence is valid or not
          if (nextOccurrenceDateTime.add(Duration(minutes: 25)).isAfter(now)) {
            return start
                ? nextOccurrenceDateTime
                : DateTime(
                    nextOccurrenceDay.year,
                    nextOccurrenceDay.month,
                    nextOccurrenceDay.day,
                    nextOccurrence.endTime!.hour,
                    nextOccurrence.endTime!.minute);
          }
        }
        // if no valid occurence found then return the first next occurence
        return start
            ? nextOccurrenceDateTime
            : DateTime(
                  nextOccurrenceDay.year,
                  nextOccurrenceDay.month,
                  nextOccurrenceDay.day,
                  nextOccurrence.endTime!.hour,
                  nextOccurrence.endTime!.minute);
      }
    } else {
      return DateTime(now.year);
    }
  }

  Occurrence _getNextOccurrenceObject({required DateTime now}) {
    // Get the next occurrence of the program based on the start date and frequency
    DateTime nextOccurrenceDay = _getNextOccurrenceDay(now: now);
    // Find the next occurrence day in the days list
    occurrences!.sort();
    return occurrences!.nearestFutureDayIndex(nextOccurrenceDay.weekday);
  }

  DateTime _getNextOccurrenceDay({required DateTime now}) {
    occurrences!.sort();
    Occurrence nextOccurrence =
        occurrences!.nearestFutureDayIndex(startDate!.weekday);
    int daysToAdd = (nextOccurrence.dayOfWeek + 1) - startDate!.weekday;
    DateTime nextOccurrenceDate = DateTime(
        startDate!.year,
        startDate!.month,
        startDate!.day + daysToAdd,
        nextOccurrence.startTime!.hour,
        nextOccurrence.startTime!.minute);
    // if occurence date is valid then return
    if (now.subtract(Duration(minutes: 25)).isBefore(nextOccurrenceDate)) {
      return nextOccurrenceDate;
    } else if (frequency!.isMonthlyOrMore) {
      int monthsDiff =
          GregorianDate.differenceInMonths(startDate!, now).months +
              (now.day < startDate!.day ? 1 : 0);
      int freqNumeric = frequency!.occurrenceFrequencyMonthly;
      int monthsToAdd = ((monthsDiff ~/ freqNumeric) * freqNumeric) +
          (monthsDiff % freqNumeric == 0 ? 0 : freqNumeric);

      DateTime newMonth =
          DateTime(startDate!.year, startDate!.month + monthsToAdd, 1);
      DateTime? nextOccurrenceDay = _findOccurrenceInMonth(newMonth, now.day);

      if (nextOccurrenceDay == null) {
        newMonth = DateTime(newMonth.year,
            newMonth.month + frequency!.occurrenceFrequencyMonthly, 1);
        nextOccurrenceDay = _findOccurrenceInMonth(newMonth);
      }
      nextOccurrenceDate = nextOccurrenceDay ?? newMonth;
    } else {
      // if occurence is weekly then check for next occurence by adding one day.
      var nowCopy = now;
      DateTime? ans;
      while (_isWeekScheduled(startDate!, nowCopy, frequency!) &&
          !occurrences!.isWeekDayScheduled(nowCopy.weekday - 1)) {
        nowCopy = nowCopy.add(Duration(days: 1));
      }

      if (_isWeekScheduled(startDate!, nowCopy, frequency!) &&
          occurrences!.isWeekDayScheduled(nowCopy.weekday - 1)) {
        ans = nowCopy;
      }

      /// assign the new [ans] to [nextOccurrenceDate]
      if (ans == null) {
        final diff = now.difference(startDate!);
        // Number of full weeks since start date
        final weeks = (diff.inDays / 7).floor();
        // Num weeks until next occurrence
        final weeksToAdd = (weeks ~/ frequency!.occurrenceFrequency) +
            frequency!.occurrenceFrequency;
        nextOccurrenceDate = startDate!.add(Duration(days: weeksToAdd * 7));
      } else {
        nextOccurrenceDate = ans;
      }
    }
    return nextOccurrenceDate;
  }

  bool _isWeekScheduled(DateTime start, DateTime now, Frequency frequency) {
    final diff = now.difference(start);

    final diffInWeeks = (diff.inDays / 7).floor();

    return diffInWeeks % frequency.occurrenceFrequency == 0;
  }

  DateTime? _findOccurrenceInMonth(DateTime currentMonth,
      [int startingDayOfWeek = 1]) {
    for (int i = startingDayOfWeek; i <= currentMonth.numDaysInMonth; i++) {
      if (DateTime(currentMonth.year, currentMonth.month, i)
          .isNthWeek(occurrences!.monthlyOccurrenceType!)) {
        startingDayOfWeek = i;
        break;
      }
    }

    for (int i = startingDayOfWeek;; i++) {
      if (occurrences!.bothTimesSetDaysList.contains(
              DateTime(currentMonth.year, currentMonth.month, i).weekday - 1) &&
          !DateTime(
                  currentMonth.year,
                  currentMonth.month,
                  i,
                  occurrences!
                      .nearestFutureDayIndex(
                          DateTime(currentMonth.year, currentMonth.month, i)
                              .weekday)
                      .startTime!
                      .hour,
                  occurrences!
                      .nearestFutureDayIndex(
                          DateTime(currentMonth.year, currentMonth.month, i)
                              .weekday)
                      .startTime!
                      .minute)
              .isBefore(DateTime.now())) {
        return DateTime(currentMonth.year, currentMonth.month, i);
      }
      if (DateTime(currentMonth.year, currentMonth.month, i).weekday == 7) {
        break;
      }
    }
    return null;
  }

  bool scheduledXDay(DateTime day) {
    final now = day;
    final todayWkDay = now.weekday - 1;
    if (!(occurrences?.bothTimesSetDaysList ?? []).contains(todayWkDay)) {
      return false;
    }
    final start = startDate;
    if (frequency!.isMonthlyOrMore) {
      final monthlyOccurrenceType = occurrences!.monthlyOccurrenceType;
      int monthsDiff = GregorianDate.differenceInMonths(start!, now).months;
      return now.isNthWeek(monthlyOccurrenceType!) &&
          monthsDiff % frequency!.occurrenceFrequencyMonthly == 0;
    } else if (now.difference(start!).inDays < 7 ||
        (now.difference(start).inDays ~/ 7) % frequency!.occurrenceFrequency ==
            0) {
      return true;
    }
    return false;
  }

  bool get hasNoClient => personalProgramStage == PersonalProgramStage.noClient;

  bool get hasNewClient =>
      personalProgramStage == PersonalProgramStage.newClient;

  bool get awaitingFDUpdate =>
      personalProgramStage == PersonalProgramStage.awaitingFDUpdate;

  bool get isPlanSentToClient =>
      personalProgramStage == PersonalProgramStage.planSentToClient;

  bool get isPlanDeclined =>
      personalProgramStage == PersonalProgramStage.planDeclined;

  bool get isPlanAccepted =>
      personalProgramStage == PersonalProgramStage.planAccepted;

  bool get isEditable => isGroup! || hasNoClient || isPlanAccepted;

  bool get isActive =>
      isGroup != null &&
          ((isGroup! && nonAuthorOrSGParticipants.isNotEmpty) ||
          (!isGroup! && isPlanAccepted));

  List<Participant> get nonAuthorOrSGParticipants => participants
      .where((part) => !part.isSpecialGuest && part.userId != author)
      .toList();

  bool isUserParticipantAndCompletedFE(String userId) =>
      participantIds.contains(userId) && _hasUserFinishedFE(userId);

  bool _hasUserFinishedFE(String userId) {
    if (userId == author) return true;
    if (userId == specialGuest) return true;
    if (!isGroup!) return isPlanAccepted;
    return firstExperienceList?.hasUserFinishedFE(userId) ?? false;
  }

  bool userHasAvailableFirstExperience(String userId) {
    if (userId == author) return false;
    if (!isGroup!) return !isPlanAccepted;
    return firstExperienceList?.hasFirstExperienceAvailableToUse(userId) ??
        true;
  }

  bool userUnderFirstExperience(String userId) {
    if (userId == author) return false;
    if (userId == specialGuest) return false;
    if (!isGroup!) return !isPlanAccepted;
    if (firstExperienceList?.getFirstExpByUserId(userId) == null) {
      return false;
    } else {
      return !_hasUserFinishedFE(userId);
    }
  }

  bool get isCapacityFull {
    if (capacity == null) return false;
    return participantIds.length - 1 - (specialGuest != null ? 1 : 0) >=
        capacity!;
  }

  String get capacityRemainingString {
    int numNonAuthorOrSGParticipants =
        participantIds.length - 1 - (specialGuest != null ? 1 : 0);
    if (isGroup! && closeWhenBegins! && startDate!.isBefore(TimeStamp.now())) {
      return AppLanguage.programAlreadyStarted;
    } else if (numNonAuthorOrSGParticipants >= capacity!) {
      return AppLanguage.programFull;
    } else {
      if (_remainingCapacity != null) {
        return _spotsRemainingString;
      } else {
        return "";
      }
    }
  }

  String get _spotsRemainingString {
    String result = AppLanguage.spotsLeft(_remainingCapacity!);
    if (_menOnly) {
      result += " (${AppLanguage.fellasOnly.toLowerCase()})";
    } else if (_womenOnly) {
      result += " (${AppLanguage.ladiesOnly.toLowerCase()})";
    }
    return result;
  }

  int? get _remainingCapacity {
    if (capacity != null) {
      return capacity! - nonAuthorOrSGParticipants.length;
    } else {
      return null;
    }
  }

  bool get _menOnly => forMen && !forWomen;

  bool get _womenOnly => !forMen && forWomen;

  String get ageRangeString => "$minAge - $maxAge";

  bool get hasActiveGoal => isGroup! || (!isGroup! && isPlanAccepted);

  bool get hasDisclaimer => disclaimer != null && disclaimer!.isNotEmpty;

  static ToggleButtonList programModeFilters = ToggleButtonList(list: [
    ToggleButton(
        key: AppConstants.programModePersonal,
        text: AppLanguage.personal,
        value: false),
    ToggleButton(
        key: AppConstants.programModeGroup,
        text: AppLanguage.group,
        value: false),
    ToggleButton(
        key: AppConstants.programModeInPerson,
        text: AppLanguage.inPerson,
        value: false),
    ToggleButton(
        key: AppConstants.programModeVirtual,
        text: AppLanguage.virtual,
        value: false),
    ToggleButton(
        key: AppConstants.programModeInGym,
        text: AppLanguage.inGym,
        value: false),
    ToggleButton(
        key: AppConstants.programModeInPool,
        text: AppLanguage.inPool,
        value: false),
    ToggleButton(
        key: AppConstants.programModeInStudio,
        text: AppLanguage.inStudio,
        value: false),
    ToggleButton(
        key: AppConstants.programModeIsOutdoors,
        text: AppLanguage.isOutdoors,
        value: false),
    ToggleButton(
        key: AppConstants.programModeIsOnField,
        text: AppLanguage.isOnField,
        value: false),
    ToggleButton(
        key: AppConstants.programModeIsIndoors,
        text: AppLanguage.isIndoors,
        value: false),
    ToggleButton(
        key: AppConstants.programModeHomeVisit,
        text: AppLanguage.homeVisit,
        value: false),
    ToggleButton(
        key: AppConstants.programModeOnCourt,
        text: AppLanguage.onCourt,
        value: false),
  ]);

  static String getProgramId(UserModel userModel) =>
      "${userModel.userId}${AppConstants.databaseAddressDelimeter}${DateTime.now().forID}";

  static Program InitializeDraft(UserModel userModel) {
    double minAge = AppConstants.nonMinorMinAge;
    double maxAge = AppConstants.maximumAge;
    if (userModel.isMinor) {
      minAge = AppConstants.minimumAge;
      maxAge = AppConstants.minorMaxAge;
    }
    return Program(
      author: userModel.userId,
      id: getProgramId(userModel),
      title: "",
      avatar: "",
      capacity: 1,
      lowIntensity: false,
      midIntensity: false,
      highIntensity: false,
      minAge: minAge.toInt(),
      maxAge: maxAge.toInt(),
      forMen: false,
      forWomen: false,
      closeWhenBegins: true,
      isVirtual: false,
      isOnlyVirtual: false,
      inPerson: false,
      inGym: false,
      inPool: false,
      inStudio: false,
      isOutdoors: false,
      isOnField: false,
      isIndoors: false,
      homeVisit: false,
      onCourt: false,
      focus: [],
      availableDays: [],
      availablePeriods: {
        AppConstants.availableMornings: false,
        AppConstants.availableAfternoons: false,
        AppConstants.availableEvenings: false,
      },
      pluses: [],
      participantIds: [],
      isDraft: true,
      linkedStudys: [],
      linkedVideos: [],
      goal: Goal(title: AppLanguage.draftGoalTitle),
      isOpen: null,
    );
  }
}

enum PersonalProgramStage {
  noClient,

  // If personal program, shows true when new villager joins program and ET hasn't seen it yet
  newClient,

  awaitingFDUpdate,

  // True once author has sent the client the plan by submitting agenda pop up
  planSentToClient,

  // Client accepted the plan and was successfully charged for the program
  planAccepted,

  // Client declined the plan
  planDeclined
}

extension PersonalProgramStageExtension on PersonalProgramStage {
  static PersonalProgramStage? getPersonalProgramStageFromName(String? name) {
    if (name != null) {
      Iterable<PersonalProgramStage> persProgStage =
      PersonalProgramStage.values.where((stage) => stage.name == name);
      if (persProgStage.isNotEmpty) return persProgStage.first;
    }
    return null;
  }
}

class SeshSession {
  final String chatId;
  final String seshId;

  SeshSession({required this.chatId, required this.seshId});
}
