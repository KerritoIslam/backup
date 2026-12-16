import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/widgets/location_chooser.dart';
import 'package:mura/widgets/text_display.dart';

class SignUpLocationChooser extends StatelessWidget {
  const SignUpLocationChooser({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SignupModel signupModel = SignupModel.of(context);
    
    return LocationChooser(
      citiesOnly: true,
      onSelected: (Map<String, dynamic> list) => {
        signupModel.basedInPosition = list[AppConstants.location],
        signupModel.basedInCity = list[AppConstants.basedInCity] ?? "",
        signupModel.basedInStateRegion = list[AppConstants.basedInStateRegion] ?? "",
        signupModel.basedInUS = list[AppConstants.basedInUS] ?? false,
      },
      address: signupModel.basedInCity.isNotEmpty && signupModel.basedInStateRegion.isNotEmpty
      ? "${signupModel.basedInCity}, ${signupModel.basedInStateRegion}" : null,
      color: FontColor.feint,
      position: signupModel.basedInPosition,
      fontSize: FontSize.normal,
      fontWeight: FontWeight.normal,
      hideCurrentLocationButton: true,
    );
  }
}