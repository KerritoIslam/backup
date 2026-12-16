import 'package:flutter/material.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'user_draggable_content.dart';

class UserDraggable extends StatelessWidget {
  const UserDraggable({super.key, required this.user, required this.dragDisabled, required this.chiefsRow, required this.numChiefs});

  final BelieverMotivator user;
  final bool dragDisabled;
  final bool chiefsRow;
  final int numChiefs;

  @override
  Widget build(BuildContext context) {
    return Draggable<BelieverMotivator> (
      maxSimultaneousDrags: dragDisabled ? 0 : 1,
      feedback: UserDraggableContent(user: user, isDraggable: !dragDisabled, isChief: chiefsRow),
      data: user,
      child: UserDraggableContent(user: user, isDraggable: !dragDisabled, isChief: chiefsRow)
    );
  }
}