import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

import '../../glass_container.dart';
import '../../space.dart';

class ChecklistExpansionPanelList extends StatelessWidget {
  const ChecklistExpansionPanelList({super.key, required this.list});

  final List<ChecklistExpansionPanel> list;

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

class ChecklistExpansionPanel extends StatelessWidget {
  const ChecklistExpansionPanel({super.key, required this.completed, required this.titleText, required this.fields});
  
  final bool completed;
  final String titleText;
  final Widget fields;
  final double _checkBoxSize = 20;

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      child: ExpansionTile(
        controlAffinity: ListTileControlAffinity.trailing,
        leading:  SizedBox(
          height: _checkBoxSize,
          width: _checkBoxSize,
          child: completed ? Icon(Icons.check_circle_outline) : Icon(Icons.circle_outlined),
        ),
        title: Align(alignment: Alignment.centerLeft, child: ExpansionTitle(text: titleText)),
        children: [fields],
      )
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

class ChecklistItem extends StatelessWidget {
  const ChecklistItem({super.key, required this.text, required this.completed});

  final String text;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: completed ? Icon(Icons.check_circle_outline) : Icon(Icons.circle_outlined)
          ),
          Space(),
          Expanded(
            flex: 8,
            child: TextDisplay(
              text: text, 
              textAlign: TextAlign.left,
              fontSize: FontSize.large,
              fontColor: FontColor.darkest
            )
          )
        ]
      )
    );
  }
}