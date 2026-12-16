import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:countries_utils/countries_utils.dart';
import 'package:country_currency_pickers/country_pickers.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/extensions/double.dart';
import 'package:mura/widgets/program/widgets/main_view_content/functions/program_rate.dart';

Future<String> getClientPrice (String userBasedIn, String userPhoneNumber, ProgramPricingService programService) async {
    final programPrice = programService.finalRate;
    final programCurrency = programService.programCurrencyName;
    final personalPriceRangeMin = programService.priceRangeMin;
    final personalPriceRangeMax = programService.priceRangeMax;
    String userCurrencySymbol = '';
    String? userCurrency;

    if(userBasedIn.trim().isNotEmpty) {
      final countryCode = Countries.byName(userBasedIn).alpha2Code;
      userCurrency = CountryPickerUtils.getCountryByIsoCode(countryCode!).currencyCode;
    } else if(userPhoneNumber.trim().isNotEmpty) {
      final countryCode = PhoneNumber.parse(userPhoneNumber).isoCode.name.toUpperCase();
      userCurrency = CountryPickerUtils.getCountryByIsoCode(countryCode).currencyCode;
    }

    if(userCurrency == null) return '';

    if(programCurrency == userCurrency) {
      return '';
    }

    if(personalPriceRangeMin.isNotEmpty && personalPriceRangeMax.isNotEmpty) {
      final results = await Future.wait([
        _getExchange(
        price: personalPriceRangeMin, 
        fromCurrency: programCurrency, 
        toCurrency: userCurrency
      ),
      _getExchange(
        price: personalPriceRangeMax, 
        fromCurrency: programCurrency, 
        toCurrency: userCurrency
      )
      ]);

      final userExchangePriceMin = results[0];
      final userExchangePriceMax = results[1];

      if (userExchangePriceMin <= 0.0 && userExchangePriceMax <= 0.0) {
        return '';
      }      

      if (AppConstants.currenciesWithDollarSymbol.containsKey(userCurrency)) {
        userCurrencySymbol = AppConstants.currenciesWithDollarSymbol[userCurrency]!;
      } else if (AppConstants.formattedCurrencies.containsKey(userCurrency)) {
        userCurrencySymbol = AppConstants.formattedCurrencies[userCurrency]!;
      }  else {
        userCurrencySymbol = NumberFormat.simpleCurrency(name: userCurrency).currencySymbol;
      }
      return '$userCurrencySymbol${userExchangePriceMin.twoDecimalPlace()} - ${userExchangePriceMax.twoDecimalPlace()}/mo';
    }

    final userExchangePrice = await _getExchange(
      price: programPrice, 
      fromCurrency: programCurrency, 
      toCurrency: userCurrency
    ); 
    if (userExchangePrice <= 0.0) {
      return '';
    }
    if (AppConstants.currenciesWithDollarSymbol.containsKey(userCurrency)) {
      userCurrencySymbol = AppConstants.currenciesWithDollarSymbol[userCurrency]!;
    } else if (AppConstants.formattedCurrencies.containsKey(userCurrency)) {
      userCurrencySymbol = AppConstants.formattedCurrencies[userCurrency]!;
    }  else {
      userCurrencySymbol = NumberFormat.simpleCurrency(name: userCurrency).currencySymbol;
    }

    return '$userCurrencySymbol${userExchangePrice.twoDecimalPlace()}/mo';
  }

  Future<double> _getExchange ({
    required String price,
    required String fromCurrency,
    required String toCurrency
  }) async {
    final uri = Uri.https(
      AppConstants.exchangeRateHost,
      '/convert',
      { 
        'access_key': AppConstants.exchangeRateAccessKey,
        'from': fromCurrency, 
        'to': toCurrency, 
        'amount': price
      }
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['result'];
    }
    return 0.0;
  } 

  bool isUserInProgramAuthorLocation({ 
    required String userBasedInCountry, 
    required String userPhoneNumber, 
    required String authorBasedInCountry, 
    required String authorPhoneNumber, })
  {
    bool isMatch = false;
    if (userBasedInCountry.trim().isNotEmpty && authorBasedInCountry.trim().isNotEmpty) {
      if (userBasedInCountry.toLowerCase() == authorBasedInCountry.toLowerCase()) {
        isMatch = true;
        return isMatch;
      }
    }

    if (isMatch == false && userPhoneNumber.isNotEmpty && authorPhoneNumber.isNotEmpty) {
      final userParsedPhoneNumber = PhoneNumber.parse(userPhoneNumber).isoCode.name.toString();
      final authorParsedPhoneNumber = PhoneNumber.parse(authorPhoneNumber).isoCode.name.toString();

      if (userParsedPhoneNumber == authorParsedPhoneNumber) {
        isMatch = true;
        return isMatch;
      }
    }

    // to be updated when user fields are consistent with 'based_in_country'
    // and 'phone_number'
    if (isMatch == false) {
      String? userCountryCode;
      String? authorCountryCode;

      if(userBasedInCountry.isNotEmpty && authorPhoneNumber.isNotEmpty) {
        final countryByName = Countries.byName(userBasedInCountry);
        final parsedPhoneNumber = PhoneNumber.parse(authorPhoneNumber);

        userCountryCode = countryByName.alpha2Code;
        authorCountryCode = parsedPhoneNumber.isoCode.name.toUpperCase();

        final userCurrencyName = CountryPickerUtils.getCountryByIsoCode(userCountryCode!).currencyCode;
        final authorCurrencyName = CountryPickerUtils.getCountryByIsoCode(authorCountryCode).currencyCode;

        if (!AppConstants.supportedStripeCurrencies.contains(userCurrencyName) && authorCurrencyName == 'USD') {
          return true;
        } 
      } else if(userPhoneNumber.isNotEmpty && authorBasedInCountry.isNotEmpty) {
        final countryByName = Countries.byName(authorBasedInCountry);
        final parsedPhoneNumber = PhoneNumber.parse(userPhoneNumber);

        authorCountryCode = countryByName.alpha2Code;
        userCountryCode = parsedPhoneNumber.isoCode.name.toUpperCase();

        final userCurrencyName = CountryPickerUtils.getCountryByIsoCode(userCountryCode).currencyCode;
        final authorCurrencyName = CountryPickerUtils.getCountryByIsoCode(authorCountryCode!).currencyCode;

        if (!AppConstants.supportedStripeCurrencies.contains(userCurrencyName) && authorCurrencyName == 'USD') {
          return true;
        } 
      }
    }

    // to be removed when all user db fields are consistent with 'based_in_country'
    // and 'phone_number'
    if (isMatch == false) {
      String userCountryCode = '';
      String authorCountryCode = '';
      String userPhoneNumberCode = '';
      String authorPhoneNumberCode = '';

      if (userBasedInCountry.isNotEmpty && userBasedInCountry != '') {
        userCountryCode = Countries.byName(userBasedInCountry).alpha2Code ?? '';
      }

      if (authorBasedInCountry.isNotEmpty && authorBasedInCountry != '') {
        authorCountryCode = Countries.byName(authorBasedInCountry).alpha2Code ?? '';
      }

      if (userPhoneNumber.isNotEmpty && userPhoneNumber != '') { 
        userPhoneNumberCode = PhoneNumber.parse(userPhoneNumber).isoCode.name;
      }

      if (authorPhoneNumber.isNotEmpty && authorPhoneNumber != '') {
        authorPhoneNumberCode = PhoneNumber.parse(authorPhoneNumber).isoCode.name;
      }

      if ((userCountryCode.isNotEmpty && authorPhoneNumberCode.isNotEmpty) && userCountryCode == authorPhoneNumberCode) {
        return isMatch = true;
      }

      if((userPhoneNumberCode.isNotEmpty && authorCountryCode.isNotEmpty) && userPhoneNumberCode == authorCountryCode) {
        return isMatch = true;
      }
    }
    return false;
  }