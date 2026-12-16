import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/widgets/user_list/widgets/user_card.dart';

class UserDraggableContent extends StatelessWidget {
  const UserDraggableContent({super.key, this.user, required this.isDraggable, required this.isChief});

  final BelieverMotivator? user;
  final bool isDraggable;
  final bool isChief;

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height * .17;
    return Stack(
      alignment: isChief ? AlignmentDirectional.topStart : AlignmentDirectional.bottomStart,
      children: [
        UserCard(
          user: user,
          onTap: (tapUser) {
            if (tapUser != null) {
              Navigator.pop(context);
              Navigation.openProfile(context,
                  userId: user!.userId, replaceCurrent: true);
            }
          }),
        if (isDraggable)
          Positioned(
            top: height * .1,
            child: const Icon(Icons.drag_indicator, color: AppColors.white)),
    ]);
  } 
}
