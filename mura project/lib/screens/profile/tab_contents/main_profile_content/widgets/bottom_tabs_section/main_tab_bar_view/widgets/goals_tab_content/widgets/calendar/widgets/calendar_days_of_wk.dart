import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarDaysOfWeekRow extends StatelessWidget {
  const CalendarDaysOfWeekRow({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * .03,
      child: Row(
        children: [
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              itemBuilder: (context, dayIndex) {
                if (dayIndex == 6) dayIndex = -1;
                return SizedBox(
                  width: MediaQuery.of(context).size.width / 7,
                  child: Center(
                    child: Text(DateFormat().dateSymbols.NARROWWEEKDAYS[dayIndex + 1])
                  )
                );
              }
            )
          )
        ],
      )
    );
  }
}