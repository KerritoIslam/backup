import 'package:flutter/material.dart';
import 'package:mura/extensions/double.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/frequency.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/controllers/firebase/database.dart';

import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:intl/intl.dart';
import 'package:countries_utils/countries_utils.dart';
import 'package:country_currency_pickers/country_pickers.dart';

String programCurrencySymbol = '';

// singleton class to make Program currency name and 
// final rate globally accessible
class ProgramPricingService {
  static final Map<String, ProgramPricingService> _instances = {};
  factory ProgramPricingService(String programId) => _instances.putIfAbsent(programId, () => ProgramPricingService._internal(programId));
  ProgramPricingService._internal(this.programId);

  final String programId;
  String? _programCurrencyName;
  String? _finalRate;
  String? _priceRangeMin;
  String? _priceRangeMax;

  void setProgramCurrency({ required String programCurrencyName }) => _programCurrencyName = programCurrencyName;
  void setProgramFinalRate ({ required String finalRate }) => _finalRate = finalRate;
  void setPersonalProgramRate({ required String priceRangeMin, required String priceRangeMax }) {
    _priceRangeMin = priceRangeMin;
    _priceRangeMax = priceRangeMax;
  }

  String get programCurrencyName => _programCurrencyName ?? 'USD';
  String get finalRate => _finalRate ?? '';
  String get priceRangeMin => _priceRangeMin ?? '';
  String get priceRangeMax => _priceRangeMax ?? '';
}

String getRateString(
  BuildContext context,
  Program program,
) {
  String finalRate = "-";
  UserModel userModel = UserModel.of(context);
  if (program.invitedSpecialGuest == userModel.userId) {
    return AppLanguage.join;
  } else if (program.hasRate) {
    if (program.isGroup!) {
      finalRate = program.finalRate!.round().toString();
      ProgramPricingService(program.id!).setProgramFinalRate(finalRate: finalRate);
      // Personal program rate must be calculated
    } else {
      finalRate = getPersonalProgramRate(program);
    }
  } else {
    return "";
  }

  getUserCurrency(userId: userModel.userId, program: program);
  return "$programCurrencySymbol$finalRate/mo";
}

String getPersonalProgramRate(Program program) {
  late double rate;
  late int numDays;
  double? hrsPerDay = program.hrsPerDay;
  if (program.planHasBeenSet) {
    if (program.finalRate != null &&
        program.occurrences != null &&
        program.occurrences!.bothTimesSetDaysList.isNotEmpty &&
        program.frequency != null) {
      rate = program.finalRate!;
      numDays = program.occurrences!.bothTimesSetDaysList.length;
      int frequency = program.frequency!.occurrencesInAYear;
      double hrsPerDay = program.occurrences!.getHrsPerDay;
      double price = _calculatePrice(frequency, rate, numDays, hrsPerDay);
      return price.oneDecimalPlace();
    }
  } else {
    if (program.originalRate != null && (program.availableFrequencies?.isNotEmpty ?? false)) {
      rate = program.originalRate!;

      // Hours per day will be 0 if not yet set in Agenda for personal program,
      // but for calculation purposes it should be null
      if (hrsPerDay == 0) hrsPerDay = null;
      double minHrsPerDay = hrsPerDay ?? AppConstants.minEstimatedHrsPerDayPersonalProgram;
      double maxHrsPerDay = hrsPerDay ?? AppConstants.maxEstimatedHrsPerDayPersonalProgram;

      numDays = program.availableDays.length;
      List<Frequency> availableFrequencies = program.availableFrequencies ?? [];
      availableFrequencies.sort();

      // Sorted from most frequent to least frequent
      int minFrequency = availableFrequencies[availableFrequencies.length - 1].occurrencesInAYear;
      int maxFrequency = availableFrequencies[0].occurrencesInAYear;

      // Equation: (# of classes ÷ 12) x hourly rate x # of avail days x hrs/day
      double priceRangeMin = _calculatePrice(minFrequency, rate, 1, minHrsPerDay);
      double priceRangeMax = _calculatePrice(maxFrequency, rate, numDays, maxHrsPerDay);
      
      ProgramPricingService(program.id!).setPersonalProgramRate(
        priceRangeMin: priceRangeMin.round().toString(), 
        priceRangeMax: priceRangeMax.round().toString()
      );

      return "${priceRangeMin.oneDecimalPlace()} - ${priceRangeMax.round()}";
    }
  }
  return "";
}

double _calculatePrice(int frequency, double rate, int days, double hrsPerDay) =>
    (frequency / AppConstants.monthsInAYear) * rate * days * hrsPerDay;

Future<void> getUserCurrency({ String? userId, Program? program }) async {
  Database database = Database(userId: userId!);
  final userLocation = await database.getUserProgramLocation(authorID: program?.author);

  String userCountry = userLocation?[AppConstants.basedInCountry];
  String userPhoneNumber = userLocation?[AppConstants.phoneNumber];
  String? countryCode;
  
  try {
    if(userCountry.trim().isNotEmpty && userCountry.isNotEmpty) {
      final countryByName = Countries.byName(userCountry);
      countryCode = countryByName.alpha2Code;
    }    
  } catch (e) {
    countryCode = null;
  }

  if (countryCode == null && userPhoneNumber.trim().isNotEmpty && userPhoneNumber.isNotEmpty) {
    final parsedPhoneNumber = PhoneNumber.parse(userPhoneNumber);
    countryCode = parsedPhoneNumber.isoCode.name.toUpperCase();
  }

  // if country is still null
  countryCode ??= 'US';

  final currencyName = CountryPickerUtils.getCountryByIsoCode(countryCode).currencyCode;
  ProgramPricingService(program!.id!).setProgramCurrency(programCurrencyName: currencyName!);

  if (!AppConstants.supportedStripeCurrencies.contains(currencyName)) {
    final currencyName = NumberFormat.simpleCurrency(name: 'USD').currencyName!;
      programCurrencySymbol = AppConstants.currenciesWithDollarSymbol[currencyName]!;
    return;
  }

  if (AppConstants.currenciesWithDollarSymbol.containsKey(currencyName)) {
    final customSymbol = AppConstants.currenciesWithDollarSymbol[currencyName];
    programCurrencySymbol = customSymbol!;
    return;
  }

  if (AppConstants.formattedCurrencies.containsKey(currencyName)) {
    final customSymbol = AppConstants.formattedCurrencies[currencyName];
    programCurrencySymbol = customSymbol!;
    return;
  }

  final symbol = NumberFormat.simpleCurrency(name: currencyName).currencySymbol;
  programCurrencySymbol = symbol;
  return;
}