import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/edit_icon/edit_icon.dart';

class EditIconDraggable extends StatelessWidget {
  const EditIconDraggable({super.key, required this.alignment, this.onPressed});

  final Alignment alignment;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: EdgeInsets.all(Dimensions.NORMAL_SPACE),
        child: Draggable<String>(
          data: "",
          feedback: EditIcon(onPressed: onPressed),
          childWhenDragging: Container(),
          child: EditIcon(onPressed: onPressed),
        ),
      ),
    );
  }
}
