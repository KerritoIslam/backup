import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/scroll_wheel_input.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class CalendarYearPicker extends StatelessWidget {
  const CalendarYearPicker({
    super.key,
    required this.selectedYear,
    required this.userInfo,
    required this.onSelectedYearChange,
  });

  final int selectedYear;
  final UserInfo userInfo;
  final Function(int) onSelectedYearChange;

  @override
  Widget build(BuildContext context) {
    int thisYear = DateTime.now().year;
    int startYear = userInfo.dateJoinedMura?.year ?? thisYear;
    List<String> yearsList =
        List.generate(thisYear + 10 - startYear, (x) => (x + startYear).toString());
    return Padding(
        padding: EdgeInsets.only(right: Dimensions.NORMAL_MARGIN),
        child: TappableContainer(
          child: Row(
            children: [
              TextDisplay(
                text: selectedYear.toString(),
                fontSize: FontSize.xlarge,
                fontWeight: FontWeight.bold),
              Icon(Icons.arrow_drop_down)
            ],
          ),
          onTap: () => AppDialog.baseDialog(context,
              contentBox: Container(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .3),
                  width: MediaQuery.of(context).size.width * .95,
                  child: ScrollWheelInput(
                    valuesList: yearsList,
                    onSelectedChanged: (int index) =>
                        onSelectedYearChange(int.parse(yearsList[index])),
                    initialValue: selectedYear.toString(),
                  )))));
  }
}
