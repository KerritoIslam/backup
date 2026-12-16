import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/intensity_icon.dart';
import 'package:mura/widgets/program/widgets/main_view_content/functions/program_rate.dart';
import 'package:mura/widgets/space.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';

class BottomRow extends StatefulWidget {
  const BottomRow(
      {super.key,
      required this.program,
      required this.checklist,
      required this.currentUserInfo,
      required this.reloadPage,
      this.isBcast = false,
      this.currentPosition,
      this.isAgenda = false});
  
  final bool isBcast;
  final Position? currentPosition;
  final Checklist checklist;
  final UserInfo currentUserInfo;
  final Program program;
  final Function()? reloadPage;
  final bool isAgenda;

  @override
  State<BottomRow> createState() => _BottomRowState();
}

class _BottomRowState extends State<BottomRow> {
  double iconSize = 20;

  late UserModel userModel;
  late Database database;
  String userPrice = '';
  bool isUserPrice = false;
  void updatePriceFlex (String price) {
    setState(() {
      userPrice = price;
      isUserPrice = !isUserPrice;

      if(mounted) {
        Future.delayed(AppConstants.longReverseAction, () {
          setState(() {
            isUserPrice = false;
            userPrice = '';
          });
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    int buttonFlex = getPriceButtonFlex(getRateString(context, widget.program),
        isEnter: (!widget.isAgenda &&
            widget.program.userIsParticipantAuthor(userModel.userId)));
    int userButtonFlex = getPriceButtonFlex(userPrice, isUserPrice: isUserPrice);
    if (widget.isAgenda) iconSize = 30;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
            flex: 4,
            child: Align(
              alignment: widget.isAgenda
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: IntensityIcon(
                seshProgram: widget.program,
                size: widget.isAgenda ? iconSize : iconSize * 1.4,
                alignment: widget.isAgenda
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
              ),
            )),
        if (!widget.isAgenda && !widget.isBcast)
          Expanded(
            flex: userPrice.trim().isNotEmpty ? userButtonFlex : buttonFlex,
            child: Column(
              children: [
                PriceButton(
                  currentPosition: widget.currentPosition,
                  currentUserInfo: widget.currentUserInfo,
                  checklist: widget.checklist,
                  program: widget.program,
                  reloadPage: widget.reloadPage, 
                  onUpdatePrice: updatePriceFlex),
                Space(
                  spacing: Spacing.xsmall,
                )
              ],
            ),
          )
      ],
    );
  }

  static int getPriceButtonFlex(String rateString, {bool isEnter = false, bool isUserPrice = false}) {
    if (isEnter || rateString == AppLanguage.join) return 1;
    int stringLength = rateString.length;
    if (isUserPrice && stringLength > 20) return 9;
    if (isUserPrice && stringLength > 19) return 7;
    if (stringLength > 15) return 5;
    if (stringLength > 14) return 4;
    if (stringLength > 9) {
      return 3;
    } else {
      return 2;
    }
  }
}
