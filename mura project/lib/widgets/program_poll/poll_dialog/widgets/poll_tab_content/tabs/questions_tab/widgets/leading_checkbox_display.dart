import 'package:flutter/material.dart';
import 'package:mura/widgets/checkbox.dart';

class LeadingCheckBoxDisplay extends StatelessWidget {
  const LeadingCheckBoxDisplay({
    super.key,
    required this.checked,
    required this.color,
    required this.onChanged,
    required this.multiSelect
  });

  final bool checked;
  final Color color;
  final VoidCallback onChanged;
  final bool multiSelect;

  @override
  Widget build(BuildContext context) {
    return MuraCheckbox(
      checked: checked,
      uncheckedOutlineColor: color,
      onChanged: () => onChanged(),
      type: multiSelect ? CheckboxType.square : CheckboxType.circle,
    );
  }
}