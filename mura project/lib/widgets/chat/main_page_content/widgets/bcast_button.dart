import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/dialogs/bcast_dialog.dart';
import 'package:mura/widgets/buttons.dart' as buttons;

class BcastButton extends StatelessWidget {
  const BcastButton({super.key, required this.seshProgram, this.isShow = false});

  final dynamic seshProgram;
  final bool isShow;
  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      right: !isShow ? MediaQuery.of(context).size.width * .4 : MediaQuery.of(context).size.width * .1,
      child: Padding(
        padding: EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN),
        child: buttons.BcastButton(
          width: MediaQuery.of(context).size.width * .2,
          onTap: () => _bcastDialog(context)
        )
      )
    );
  }
  _bcastDialog(BuildContext context) {
    bcastDialog(context,
      title: seshProgram.title,
      type: seshProgram is Program ? BcastType.program : BcastType.sesh ,
      typeId: seshProgram.id,
    );
  }
}