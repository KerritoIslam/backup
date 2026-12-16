import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';

class DateTimeChooser extends StatelessWidget {
  const DateTimeChooser(
      {super.key,
      required this.onSelected,
      this.firstDate,
      this.lastDate,
      this.icon,
      this.size,
      this.color,
      this.isDecorated = false,
      this.onIconTap});

  final DateTime? firstDate;
  final DateTime? lastDate;
  final IconData? icon;
  final Function(DateTime dateTime) onSelected;
  final VoidCallback? onIconTap;
  final double? size;
  final Color? color;
  final bool isDecorated;

  DateTime get now => DateTime.now();

  Future<DateTime?> _selectDate(BuildContext context) => showDatePicker(
      context: context,
      firstDate: firstDate ?? now,
      initialDate: DateTime.now(),
      lastDate: lastDate ?? DateTime(DateTime.now().year, 12, 31));

  Future<TimeOfDay?> _selectTime(BuildContext context) async {
    final selectTime = TimeOfDay.fromDateTime(firstDate ?? now);
    return await showTimePicker(
        context: context,
        initialTime: selectTime,
        initialEntryMode: TimePickerEntryMode.input,
        confirmText: AppLanguage.ok,
        cancelText: AppLanguage.cancel,
        helpText: AppLanguage.selectTime,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child ?? Container(),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return TappableIcon(
      icon ?? Icons.calendar_month,
      color: color,
      isDecorated: isDecorated,
      size: size,
      onTap: () async {
        Future.delayed(Duration(milliseconds: 500), () => onIconTap?.call());
        await _selectDate(context)
        .then((date) async {
          final time = await _selectTime(context);
          if (date == null || time == null) return;
          final dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
          onSelected(dateTime);
        });
      },
    );
  }
}
