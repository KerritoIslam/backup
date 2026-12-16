import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class ProgramExpelIcon extends StatefulWidget {
  const ProgramExpelIcon({super.key, required this.onExpel});
  final Function() onExpel;

  @override
  State<ProgramExpelIcon> createState() => _ProgramExpelIconState();
}

class _ProgramExpelIconState extends State<ProgramExpelIcon> {
  bool _isSure = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: (){
          if(_isSure){
            widget.onExpel();
          }else{
              setState(() {
            _isSure = true;
          });
          Future.delayed(AppConstants.reverseAction).then((_){
            setState(() {
              _isSure = false;
            });
          });
          }
        
        },
        child: Container(
          height: Dimensions.INVITE_BUTTON_HEIGHT,
          width: Dimensions.INVITE_BUTTON_WIDTH,
          decoration: BoxDecoration(
            color: _isSure ? AppColors.stopAccent.withOpacity(0.8) : AppColors.stopAccent,
            borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
          ),
          alignment: Alignment.center,
          child: TextDisplay(
            text: _isSure ? AppLanguage.sure : AppLanguage.expel,
            fontColor: FontColor.white,
            fontWeight: FontWeight.bold,
            fontSize: FontSize.xlarge,
          ),
      ),
    );
  }
}
