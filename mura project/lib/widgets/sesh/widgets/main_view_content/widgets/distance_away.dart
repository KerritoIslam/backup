import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/text_display.dart';

class DistanceAway extends StatelessWidget {
  const DistanceAway({super.key, required this.sesh, this.inSeekScreen = false});
  
  final Sesh sesh;
  final bool inSeekScreen;

  @override
  Widget build(BuildContext context) {
  bool basedInUS = UserModel.of(context).basedInUS;
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextDisplay(
              text: "${sesh.distanceString(inMiles: basedInUS)}${basedInUS ? 'mi' : 'km'}",
              fontWeight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
              hardCodedSize: MediaQuery.of(context).size.width * (inSeekScreen ? 0.042 : 0.03),
          ),
          TextDisplay(
            text: AppLanguage.away,
            overflow: TextOverflow.ellipsis,
            fontWeight: FontWeight.w600,
            hardCodedSize: MediaQuery.of(context).size.width * (inSeekScreen ? 0.038 : 0.027),
          ),
        ],
      )
    );
  }
}