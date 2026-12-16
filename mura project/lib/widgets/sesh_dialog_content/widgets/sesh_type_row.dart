import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/sesh_dialog_content/sesh_dialog_content.dart';
import 'package:mura/widgets/space.dart' as sp;
import '../../../objects/sesh_program.dart';
import 'package:mura/widgets/text_display.dart';
import '../../../screens/seek/widgets/info_key.dart';

class SeshTypeRow extends StatelessWidget {
  const SeshTypeRow({super.key, required this.sesh, required this.onChangedSesh});

  final Sesh sesh;
  final Function(Sesh) onChangedSesh;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InfoKey(AppLanguage.seshType),
        sp.Space(),
        Row(
          children: [
            _seshTypeButton(context, SeshType.regular.name, AppLanguage.regular),
            sp.Space(),
            _seshTypeButton(context, SeshType.event.name, AppLanguage.event),
            sp.Space(),
            _seshTypeButton(context, SeshType.fundraiser.name, AppLanguage.fundraiser),
          ],
        ),
        sp.Space(),
      ]
    );
  }

  Widget _seshTypeButton(BuildContext context, String type, String typeLang, ) {
    return Expanded(
      child: GestureDetector(
        child: Container(
          height: MediaQuery.of(context).size.height * .04,
          padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
          decoration: BoxDecoration(
              color: sesh.seshType == type ? AppColors.mainAccent: AppColors.white,
              borderRadius: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING))
          ),
          child: TextDisplay(
              text: typeLang,
              fontWeight: FontWeight.bold,
              fontColor: FontColor.primary,
              textAlign: TextAlign.center,
          ),
        ),
        onTap: (){
          sesh.seshType = type;
          onChangedSesh(sesh);
        }
      )
    ); 
  }
}