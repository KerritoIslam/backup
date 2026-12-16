import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/icon_fill_stack.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';

class DeletedPrivateUpcomingFaved extends StatelessWidget {
  const DeletedPrivateUpcomingFaved(
      {super.key,
      required this.faveId,
      required this.database,
      required this.object,
      this.isPrivate = false,
      this.isVillage = false});

  final String faveId;
  final Database database;
  final String object;
  final bool isPrivate;
  final bool isVillage;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Dimensions.SIGNUP_INPUT_HEIGHT_SMALL,
      width: MediaQuery.sizeOf(context).width,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(width: 2, color: AppColors.white)),
        color: AppColors.offWhite,
      ),
      child: Stack(
        children: [
          TextDisplay(
              text: (isPrivate) ? AppLanguage.privateObjectMessage(object) : AppLanguage.deletedObjectMessage(object),
              fontSize: FontSize.xlarge,
              fontWeight: FontWeight.bold,
              fontColor: FontColor.primary),
          if (!isVillage) Positioned(right: -4, top: -4, child: _faveStar(context, database))
        ],
      ),
    );
  }

  Widget _faveStar(BuildContext context, Database database) {
    bool isfaved = true;
    return StatefulBuilder(
    builder: (context, setState) {
      return IconFillStack(
            isSelected: isfaved,
            selectedWidget: TappableIcon(Icons.bookmark,
              size: 25, color: AppColors.spcardcolor,
              onTap: () async{
                AppMethods.showToast(context,
                    message: AppLanguage.toastMessageOnUnFaved);
                setState(() {
                  isfaved = false;
                });
                await Future.delayed(AppConstants.waitUntilDelete);
                database.removeUserFave(faveIdToRemove: faveId);
              }),
            unselectedWidget: TappableIcon(
              Icons.bookmark_outline,
              size: 30,
              color: AppColors.white,
              onTap: () async {
                AppMethods.showToast(context,
                    message: AppLanguage.toastMessageOnUnFaved);
                setState(() {
                  isfaved = false;
                });
                await Future.delayed(AppConstants.waitUntilDelete);
                database.removeUserFave(faveIdToRemove: faveId);
              },
            ),
            fillLeft: 2.5,
            fillTop: 1.8,
          );
    }
  );
  }
}
