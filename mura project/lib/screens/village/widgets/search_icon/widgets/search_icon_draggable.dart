import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/village/widgets/search_icon/search_icon.dart';

class SearchIconDraggable extends StatelessWidget {
  const SearchIconDraggable({super.key, required this.alignment, this.child});

  final Widget? child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(padding: EdgeInsets.all(Dimensions.NORMAL_SPACE),
        child: Draggable<String>(
          data: "",
          feedback: child ?? SearchIcon(),
          childWhenDragging: Container(),
          child: child ?? SearchIcon(),
        )
      )
    );
  }
}