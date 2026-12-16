import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

bcastDialog(
  BuildContext context, {
  required String title,
  required BcastType type,
  required String typeId,
  String? studyVideoAuthorId,
  Function(String)? onTap,
}) {
  final controller = TextEditingController();
  double size = MediaQuery.of(context).size.width * 0.9;
  AppDialog.baseDialog(context,
      contentBox: Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.LARGE_SPACE),
        child: GlassContainer(
          height: size / 1.45,
          width: MediaQuery.of(context).size.width,
          rounding: BorderRadius.vertical(
              top: Radius.circular(Dimensions.CARD_ROUNDING),
              bottom: Radius.circular(Dimensions.CARD_ROUNDING)),
          child: Padding(
            padding: EdgeInsets.only(
              left: Dimensions.NORMAL_MARGIN,
              right: Dimensions.NORMAL_MARGIN,
              bottom: Dimensions.LARGE_MARGIN,
              top: Dimensions.LARGE_MARGIN,
            ),
            child: Column(
              children: [
                TextDisplay(
                  text: AppLanguage.bcastovillage,
                  maxLines: 1,
                  fontWeight: FontWeight.bold,
                  overflow: TextOverflow.ellipsis,
                  fontColor: FontColor.deepBlue,
                  fontSize: FontSize.xlarge,
                ),
                Space(),
                TextFormField(
                  controller: controller,
                  textAlign: TextAlign.start,
                  minLines: 4,
                  maxLines: 7,
                  style: TextStyle(
                    fontSize: FontSize.normal.fontSize,
                    color: FontColor.primary.color,
                  ),
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    border: MaterialStateOutlineInputBorder.resolveWith(
                      (states) => OutlineInputBorder(
                        borderSide: BorderSide(
                          color: AppColors.thickWhiteBorder,
                          width: AppConstants.thickWhiteBorderWidth,
                        ),
                        borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.CARD_ROUNDING),
                        ),
                      ),
                    ),
                    contentPadding: EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
                    fillColor: AppColors.textField,
                    hintText: AppLanguage.bcasttitle,
                    hintStyle: TextStyle(fontSize: FontSize.normal.fontSize, color: Colors.white),
                  ),
                ),
                Space(spacing: Spacing.large),
                  Row(
                    children: [
                      Expanded(
                        child: SaveButton(
                          text: AppLanguage.bcast,
                          onTap: () {
                           _bcastOnTap(context,
                            message: controller.text,
                            type: type,
                            typeId: typeId,
                            studyVideoAuthorId: studyVideoAuthorId,
                            onDone: onTap);
                          }
                        ),
                      ),
                      Space(),
                      Expanded(
                        child: CancelButton(onTap: () => Navigator.pop(context))
                      )
                    ],
                    ),
              ],
            ),
          ),
          
        ),
      ));
}

_bcastOnTap(BuildContext context,
    {required String message,
    required BcastType type,
    required String typeId,
    String? studyVideoAuthorId,
    Function(String)? onDone}) {
  UserModel userModel = UserModel.of(context);
  Database database = Database(userId: userModel.userId);
  final broadcast = {AppConstants.author: userModel.userId, AppConstants.content: message};
  VillagePost newPost = VillagePost(
      author: userModel.userId,
      content: message,
      datetime: TimeStamp.now(),
      likes: [],
      shares: [],
      reports: [],
      media: [],
      bcastType: type,
      programId: type == BcastType.program ? typeId : null,
      seshId: type == BcastType.sesh ? typeId : null,
      studyVideoAuthorId:
          type == BcastType.study || type == BcastType.video ? studyVideoAuthorId : null,
      studyId: type == BcastType.study ? typeId : null,
      videoId: type == BcastType.video ? typeId : null,
      originalPost: type == BcastType.post ? typeId : null);
  if (type == BcastType.post) {
   database.uploadNewVillagePostShare(
      postId: typeId,
      content: broadcast,
      postContent: newPost.toMap(),
      onDone: (String newPostId) {
        newPost.id = newPostId;
      })
    .then((_) => AppMethods.showToast(context, message: AppLanguage.bcastovillage));
  } else {
   database.uploadNewVillagePost(value: newPost.toMap()).then((_) {
     AppMethods.showToast(context, message: AppLanguage.bcastovillage);
     Navigator.pop(context);
   });
  }
  if (type == BcastType.sesh) {
    AppMethods.showToast(context, message: AppLanguage.toastMessageOnBcastSesh);
  }
  if (type == BcastType.program) {
    AppMethods.showToast(context, message: AppLanguage.toastMessageOnBcastProgram);
  }
  if (type == BcastType.video) {
    AppMethods.showToast(context, message: AppLanguage.toastMessageOnBcastVideo);
  }
  
  onDone?.call(message);
}
