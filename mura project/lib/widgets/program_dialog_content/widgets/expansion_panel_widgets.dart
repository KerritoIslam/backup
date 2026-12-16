import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/text_display.dart';

class ProgramDialogExpansionPanelList extends StatelessWidget {
  const ProgramDialogExpansionPanelList({super.key, required this.list});

  final List<ProgramExpansionPanel> list;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) => list[index]
    );
  }
}

class ProgramExpansionPanel extends StatelessWidget {
  const ProgramExpansionPanel({super.key, required this.completed, required this.titleText, required this.fields});
  
  final bool completed;
  final String titleText;
  final Widget fields;
  final double _completedCircleSize = 12;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      controlAffinity: ListTileControlAffinity.leading,
      trailing:  Container(
        height: _completedCircleSize,
        width: _completedCircleSize,
        decoration: BoxDecoration(
          color: completed ? AppColors.trainerRatingCircle : AppColors.stopAccent,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white)
        ),
      ),
      title: Align(alignment: Alignment.centerLeft, child: ExpansionTitle(text: titleText)),
      children: [fields],
    );
  }
}

class ExpansionTitle extends StatelessWidget {
  const ExpansionTitle({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return TextDisplay(
      text: text, 
      textAlign: TextAlign.center,
      fontSize: FontSize.xlarge,
      fontWeight: FontWeight.bold,
      fontColor: FontColor.darkest
    );
  }
}