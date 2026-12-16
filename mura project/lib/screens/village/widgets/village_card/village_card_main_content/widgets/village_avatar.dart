import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/widgets/avatar.dart';

class VillageAvatar extends StatelessWidget {
  const VillageAvatar({super.key, required this.sourceUrl, required this.userId, required this.size});

  final String sourceUrl;
  final String userId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Avatar(
        onTap: () => Navigation.openProfile(context, userId: userId),
        height: size,
        width: size,
        sourceUrl: sourceUrl,
      ),
    );
  }
}
