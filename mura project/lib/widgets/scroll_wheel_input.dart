import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class ScrollWheelInput extends StatefulWidget {
  const ScrollWheelInput({
    super.key,
    required this.valuesList,
    required this.onSelectedChanged,
    required this.initialValue
  });

  final List<String> valuesList;
  final Function(int) onSelectedChanged;
  final String initialValue;

  @override
  State<ScrollWheelInput> createState() => _ScrollWheelInputState();
}

class _ScrollWheelInputState extends State<ScrollWheelInput> {
  late int currentIndex;
  late FixedExtentScrollController _controller = FixedExtentScrollController();

  @override
  void initState() {
    super.initState();
    setState(() { 
      if(widget.initialValue.isNotEmpty) {
        int index = widget.valuesList.indexOf(widget.initialValue);
        _controller = FixedExtentScrollController(initialItem: index);
        currentIndex = index;
      } else {
        currentIndex = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * .95,
          maxHeight: FontSize.huge.fontSize * (widget.valuesList.length < 5 ? widget.valuesList.length + 2 : 6),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
          color: AppColors.white,
        ),
        child: ListWheelScrollView.useDelegate(
          controller: _controller,
          itemExtent: FontSize.huge.fontSize * 1.5,
          childDelegate: ListWheelChildLoopingListDelegate(
            children: List<Widget>.generate(
              widget.valuesList.length, 
              (index) => Container(
                width: MediaQuery.of(context).size.width * .9,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
                  color: currentIndex == index ? AppColors.glassColor : AppColors.white,
                ),
                child: TextDisplay(
                  text: widget.valuesList[index], 
                  textAlign: TextAlign.center, 
                  fontSize: FontSize.huge
                ),
              )
            ),
          ),
          onSelectedItemChanged: (int index) {
            setState(() => currentIndex = index);
            widget.onSelectedChanged(index);
          },
          physics: const FixedExtentScrollPhysics(),
          overAndUnderCenterOpacity: .4,
        ),
      ),
    );
  }
}