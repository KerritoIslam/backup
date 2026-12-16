import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class DropDownYearsButton extends StatefulWidget {
  const DropDownYearsButton({
    super.key,
    required this.onTap,
    required this.onYearChanged,
    this.initialYear,
  });

  final VoidCallback onTap;
  final int? initialYear;
  final ValueChanged<int> onYearChanged; // Add this line

  @override
  State<DropDownYearsButton> createState() => _DropDownYearsButtonState();
}

class _DropDownYearsButtonState extends State<DropDownYearsButton> {
  List<int> years = List.generate(100, (index) => DateTime.now().year - index);
  late int selectedYear;

  @override
  @override
  void initState() {
    super.initState();
    selectedYear = widget.initialYear ?? DateTime.now().year;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
        color: AppColors.mainAccent,
        border: Border.all(color: AppColors.mainAccent),
      ),
      padding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          selectedItemBuilder: (_) {
            return years
                .map((e) => Container(
                      alignment: Alignment.center,
                      child: TextDisplay(
                        text: e.toString(),
                        fontColor: FontColor.white,
                      ),
                    ))
                .toList();
          },
          iconDisabledColor: AppColors.buttonText,
          iconEnabledColor: AppColors.buttonText,
          value: selectedYear,
          items: years.map((year) {
            return DropdownMenuItem<int>(
              value: year,
              child: TextDisplay(text: year.toString()),
            );
          }).toList(),
          onChanged: (year) {
            widget.onTap();
            setState(() {
              selectedYear = year!;
              widget.onYearChanged(
                  selectedYear); // Call the callback with the new selected year
            });
          },
        ),
      ),
    );
  }
}
