
import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/checkbox.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';

import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:countries_utils/countries_utils.dart';
import 'package:country_currency_pickers/country_pickers.dart';

class HealthCardConversionRateTerms extends StatelessWidget {
  const HealthCardConversionRateTerms({
    super.key,
    required this.fontColor,
    required this.conversionTermAccepted,
    required this.onConversionTermChange,
    required this.program,
    required this.programAuthorLocation
  });

  final FontColor fontColor;
  final bool conversionTermAccepted;
  final VoidCallback onConversionTermChange;
  final Program program;
  final Map<String, dynamic>? programAuthorLocation;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MuraCheckbox(
            checked: conversionTermAccepted,
            type: CheckboxType.square,
            onChanged: (){
              if (conversionTermAccepted) {
                onConversionTermChange();
              } else {
                final userDetails = getProgramLocationAndCurrency;
                _conversionRatePopUp(context, userDetails[AppConstants.location], userDetails[AppConstants.currency]);
              }
            }
          ),
          Space(),
          TextDisplay(
            text: AppLanguage.conversionRateAccepted,
            fontColor: fontColor,
          )
        ],
      )
    );
  }

  Map<String, dynamic> get getProgramLocationAndCurrency {
    String? countryCode = '';

    try {
      final countryName = Countries.byName(programAuthorLocation?[AppConstants.basedInCountry] ?? '');
      countryCode = countryName.alpha2Code;
    } catch (e) {
      countryCode = null;
    }

    if (countryCode == null && programAuthorLocation?[AppConstants.phoneNumber] != null) {
      final parsedPhoneNumber = PhoneNumber.parse(programAuthorLocation?[AppConstants.phoneNumber]);
      countryCode = parsedPhoneNumber.isoCode.name.toUpperCase();
    }

    final currencyName = CountryPickerUtils.getCountryByIsoCode(countryCode!).currencyName;
    final location = CountryPickerUtils.getCountryByIsoCode(countryCode).name;
    
    final userDetails = {
      AppConstants.currency: currencyName,
      AppConstants.location: location
    };

    return userDetails;
  }
  

  void _conversionRatePopUp(context, location, currencyName) => Navigation.goToFullScreenPU(context,
  header: AppLanguage.conversionRateHeader,
  bodyText: AppLanguage.conversionRateTerms(location: location, currencyName: currencyName),
  buttonText: AppLanguage.iAccept,
  onButtonTap: onConversionTermChange
  );
}