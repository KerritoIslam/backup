import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';

import '../../../../../miscellaneous/constants/app_constants.dart';

class BasedInRow extends StatelessWidget {
  const BasedInRow({super.key, required this.userType, required this.userInfo});
  final UserType? userType;
  final UserInfo userInfo;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: getRegion(),
      builder: (context, snapshot) {
        final region = snapshot.data?.toLowerCase() ?? "";

        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(width: Dimensions.SMALL_SPACE),
            if (region.isEmpty) 
              Icon(Icons.location_on, color: AppColors.red, size: Dimensions.NORMAL_SPACE_PLUS)
            else Container(
              width: Dimensions.NORMAL_SPACE_PLUS,
              height: Dimensions.NORMAL_SPACE_PLUS,
              decoration: BoxDecoration(
                color: Colors.transparent,
                image: DecorationImage(
                  image: AssetImage(
                    "$region.png",
                    package: 'intl_phone_number_input/assets/flags',
                    ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: Dimensions.XSMALL_SPACE),
            TextDisplay(
              text: _location(region),
              textAlign: TextAlign.center,
              fontSize: FontSize.small,
            ),
          ],
        );
      },
    );
  }

  Future<String> getRegion() async {
    try {
      PhoneNumber number =
          await PhoneNumber.getRegionInfoFromPhoneNumber(userInfo.phoneNumber);
      return number.isoCode ?? "";
    } catch (e) {
      return "";
    }
  }

  String _location(String twoLetterCode) {
    if (userType == UserType.business ||
        userType == UserType.expert ||
        userType == UserType.trainer) {
      return "${userInfo.basedInCity}, ${userInfo.basedInStateRegion}";
    } else {
      String threeLetterCode = twoToThreeLetterCountryCode(twoLetterCode);
      return "${userInfo.basedInStateRegion}, $threeLetterCode";
    }
  }

  String twoToThreeLetterCountryCode(String twoLetterCode) {
    const Map<String, String> countries = AppConstants.countriesMap;

    return countries[twoLetterCode.toUpperCase()] ?? twoLetterCode;
  }
}
