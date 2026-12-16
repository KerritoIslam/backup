import 'package:flutter/material.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/text_display.dart';

class TopRow extends StatelessWidget {
  const TopRow(
      {super.key,
      required this.program,
      this.reloadPage,
      this.faveIcon,
      required this.isReported,
      this.isBcast = false,
      this.showEllipses = true,
      this.isAgenda = false,
      this.profileView = false,
      this.onProgramEdit,
      required this.userInfo});

  final Program program;
  final bool isAgenda;
  final Function()? reloadPage;
  final bool isReported;
  final bool showEllipses;
  final bool isBcast;
  final UserInfo userInfo;
  final bool profileView;
  final Widget? faveIcon;
  final Function(Program)? onProgramEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextDisplay(
          text: program.title,
          fontSize: isAgenda ? FontSize.normalPlus : FontSize.normal,
          fontColor: isAgenda ? FontColor.deepBlue : FontColor.programTitle,
          fontWeight: FontWeight.w800,
          overflow: TextOverflow.ellipsis),
        if (!isBcast && showEllipses)
          if (profileView)
            Transform.translate(offset: Offset(0, -4), child: faveIcon!)
          else SizedBox.shrink()
      ]);
  }
}
