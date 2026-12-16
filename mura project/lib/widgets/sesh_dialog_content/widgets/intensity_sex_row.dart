import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/seek/widgets/intensity_selectors.dart';
import 'package:mura/screens/seek/widgets/men_women_selector.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/border_labelled_box.dart';

class IntensitySexRow extends StatelessWidget {
  const IntensitySexRow({
    super.key,
    this.isDisabled = false,
    required this.iconSize,
    required this.sesh,
    required this.onChangedSesh
  });
  final bool isDisabled;
  final double iconSize;
  final Sesh sesh;
  final Function(Sesh) onChangedSesh;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: BorderLabelledBox(
            noPadding: true,
            title: AppLanguage.intensity,
            child: SizedBox(
              height: MediaQuery.of(context).size.height * .08,
              width: MediaQuery.of(context).size.width * .5,
              child: IntensitySelectors(
                iconPaddingReceived: EdgeInsets.symmetric(vertical: Dimensions.LARGE_MARGIN, horizontal: 0),
                onTapLowIntensityFilter: (){
                  sesh.lowIntensity = !sesh.lowIntensity;
                  onChangedSesh(sesh);
                },
                lowIntensitySelected: sesh.lowIntensity,
                onTapMidIntensityFilter: (){
                  sesh.midIntensity = !sesh.midIntensity;
                  onChangedSesh(sesh);
                },
                midIntensitySelected: sesh.midIntensity,
                onTapHighIntensityFilter: (){
                  sesh.highIntensity = !sesh.highIntensity;
                  onChangedSesh(sesh);
                },
                highIntensitySelected: sesh.highIntensity,
                iconSize: iconSize*1.2,
              ), 
            ),
          )
        ),
       sp.Space(spacing: sp.Spacing.large),
        Expanded(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * .125,
            width: MediaQuery.of(context).size.width * .5,
            child: Opacity(
              opacity: isDisabled ? AppConstants.disabledOpacity : 1,
              child: BorderLabelledBox(
                title: AppLanguage.For,
                noPadding: true,
                child: MenWomenSelector(
                  isProgramOrSeshDialog: true,
                  iconSize: iconSize,
                  onTapWomenFilter: (){
                    if(!isDisabled){
                        sesh.forWomen = !sesh.forWomen;
                        onChangedSesh(sesh);
                    }
                   },
                  womenSelected: sesh.forWomen,
                  onTapMenFilter: (){
                     if(!isDisabled){
                    sesh.forMen = !sesh.forMen;
                    onChangedSesh(sesh);
                   }
                  },
                  menSelected: sesh.forMen,
                ),
              ),
            )
          )
        ),
      ]
    );
  }
}