import 'package:flutter/material.dart';

class SearchIconDragTarget extends StatelessWidget {
  const SearchIconDragTarget({super.key, required this.alignment, required this.onDrop});

  final Alignment alignment;
  final Function(Alignment) onDrop;

  @override
  Widget build(BuildContext context) {
    return Align(
        alignment: alignment,
        child: DragTarget<String>(
            builder: (BuildContext context, List<dynamic> accepted, List<dynamic> rejected) {
              return SizedBox(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width / 3,
              );
            },
            onAcceptWithDetails: (data) => onDrop(alignment)));
  }
}
