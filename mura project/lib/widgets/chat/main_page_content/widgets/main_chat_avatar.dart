import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/avatar.dart';

class MainChatAvatar extends StatelessWidget {
  const MainChatAvatar({super.key, required this.otherUserId, this.size = 100, this.onTap, this.isGroup = false});

  final String? otherUserId;
  final bool isGroup;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (otherUserId?.isEmpty ?? true) {
      return Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
          color: AppColors.mainAccent
        ),
        child: Icon(isGroup ? Icons.group : Icons.person, color: AppColors.offWhite),
      );
    }
    return Center(
      child: StreamBuilder<dynamic>(
        stream: Database().getUserInfoStream(userId: otherUserId!),
        builder: (context, snapshot) {
          return Avatar(
            onTap: () {
              if (onTap == null){
                Navigation.openProfile(context, userId: otherUserId!);
              } else {
                onTap!();
              }
            },
            height: size,
            width: size,
            sourceUrl: snapshot.data != null 
                ? DatabaseCleaningMethods
                  .purifyDatabaseSnapshot(snapshot.data)[AppConstants.avatar] ?? "" : "",
          );
        }
      ),
    );
  }
}
