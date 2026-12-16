import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' as service;
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/global_key.dart';
import 'package:mura/extensions/text_editing_controller.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/screens/village/widgets/village_post_input/widgets/camera_icon.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';

class VillagePostInput extends StatefulWidget {
  const VillagePostInput(
      {super.key,
      required this.userId,
      required this.checklist,
      required this.controller});

  final ScrollController controller;
  final String userId;
  final Checklist checklist;

  @override
  State<VillagePostInput> createState() => _VillagePostInputState();
}

class _VillagePostInputState extends State<VillagePostInput> {
  late final FocusNode focusNode;
  late final TextEditingController controller;
  List<Map<String, dynamic>> mediaToUpload = [];
  bool responseEnabled = true;
  bool bCastEnabled = true;
  late Database database;
  int hintInt = 0;
  String uploadedMessage = "";
  late final GlobalKey _inputKey;
  double offset = 0;

  @override
  void initState() {
    super.initState();
    focusNode = FocusNode();
    controller = TextEditingController();
    hintInt = Random().nextInt(AppLanguage.villagePostHints.length);
    widget.controller.addListener(() {
      if (mounted) {
        setState(() {
          offset = widget.controller.offset ;
        });
      }
    });
    _inputKey = GlobalKey();
  }

  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    double textFieldHeight = _inputKey.getTextFieldHeight();
    double inputBoxHeight = textFieldHeight + Dimensions.SMALL_ICON_SIZE;
    double height = (inputBoxHeight < Dimensions.VILLAGE_INPUT_HEIGHT)
        ? Dimensions.VILLAGE_INPUT_HEIGHT
        : (inputBoxHeight < 1.7 * Dimensions.VILLAGE_INPUT_HEIGHT)
            ? inputBoxHeight
            : Dimensions.VILLAGE_INPUT_HEIGHT * 1.7;
    height = (height - offset > 0) ? height - offset : 0;
    bool checklistItemsLeft = widget.checklist.getFalseCount() > 0;
    return AnimatedContainer(
        height: height,
        duration: Duration(milliseconds: 1),
        decoration: BoxDecoration(color: AppColors.white),
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: Dimensions.SMALL_ICON_SIZE),
                    child: SingleChildScrollView(
                      child: TextFormField(
                          key: _inputKey,
                          onTap: () {
                            if (checklistItemsLeft) {
                              AppMethods.showToast(context,
                                  message: AppLanguage.checklistIncomplete);
                            }
                          },
                          textInputAction: TextInputAction.send,
                          readOnly: checklistItemsLeft,
                          onFieldSubmitted: (_) => uploadPost(),
                          onChanged: (value) =>
                              Future.delayed(Duration(milliseconds: 100), () {
                                if (mounted) setState(() {});
                              }),
                          focusNode: focusNode,
                          controller: controller,
                          textAlign: TextAlign.start,
                          minLines: 1,
                          maxLines: 20,
                          keyboardType: TextInputType.multiline,
                          style: TextStyle(
                            fontSize: FontSize.large.fontSize,
                            color: FontColor.primary.color,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            border: InputBorder.none,
                            fillColor: AppColors.textField,
                            hintText: AppLanguage.villagePostHints[hintInt],
                            contentPadding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                            hintStyle: TextStyle(
                                fontSize: FontSize.large.fontSize,
                                color: FontColor.hintText.color),
                          ),
                          inputFormatters: [
                            service.LengthLimitingTextInputFormatter(
                                AppConstants.villagePostCharacterLimit),
                          ]),
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              right: 0,
              bottom: 0,
              left: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Visibility(
                    visible: textFieldHeight > 50,
                    child: TappableIcon(
                      Icons.keyboard_return,
                      size: Dimensions.MEDIUM_ICON_SIZE,
                      color: AppColors.black,
                      onTap: () {
                        controller.insertNewLine();
                        Future.delayed(Duration(milliseconds: 100), () {
                          if (mounted) setState(() {});
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          TappableIcon(
                            Icons.mode_comment,
                            color: responseEnabled
                                ? AppColors.mainAccent
                                : AppColors.stopAccent,
                            size: 18,
                            onTap: () {
                              setState(() => responseEnabled = !responseEnabled);
                              AppMethods.showToast(context,
                                  message: !responseEnabled
                                      ? AppLanguage.disabledResponses
                                      : AppLanguage.enabledResponses);
                            },
                          ),
                          Space(),
                          TappableIcon(
                            (bCastEnabled) ? MdiIcons.bullhorn : MdiIcons.bullhornOutline,
                            color: (bCastEnabled) ? AppColors.secondaryAccent : AppColors.deepBlue,
                            size: Dimensions.SMALL_ICON_SIZE,
                            onTap: () {
                              setState(() => bCastEnabled = !bCastEnabled);
                              AppMethods.showToast(context,
                                  message: !bCastEnabled
                                      ? AppLanguage.disabledBroadCast
                                      : AppLanguage.enabledBroadCast);
                            }, 
                          ),
                          Space(
                            spacing: Spacing.ambitious,
                          ),
                          TextDisplay(
                            text: uploadedMessage,
                            fontColor: FontColor.secondaryAccent,
                            fontWeight: FontWeight.bold,
                          ),
                          Space(),
                          CameraIcon(
                              mediaToUpload: mediaToUpload,
                              addMedia: (Map<String, dynamic> media, String message) => setState(() {
                                if (media[AppConstants.type] == AppConstants.video) {
                                  _dialogmessaging("Unable to upload Video for Village.");
                                } else if (mediaToUpload.length >= 5) {
                                  _dialogmessaging("Maximum media Limit Reached");
                                } else {
                                    mediaToUpload.add(media);
                                    uploadedMessage = "$message (${mediaToUpload.length})";
                                }
                                }))
                        ]),
                  ),
                ],
              ),
            ),
          ],
        ));
  }

  Future<void> uploadPost() async {
    if (controller.text.trim().isNotEmpty || mediaToUpload.isNotEmpty) {
      List<Map<String, dynamic>> mediaContent = mediaToUpload;
      VillagePost post = VillagePost(
        author: widget.userId,
        content: controller.text,
        datetime: TimeStamp.now(),
        reports: [],
        likes: [],
        shares: [],
        isUploaded: mediaContent.isEmpty,
        responseEnabled: responseEnabled,
        bCastEnabled: bCastEnabled,
        media: mediaContent,
      );
      focusNode.unfocus();
      controller.text = "";
      setState(() {
        mediaToUpload = [];
        uploadedMessage = "";
      });
      await database.uploadNewVillagePost(value: post.toMap(), onDone: (postId) {
       post.id = postId; 
      });

      if (mediaContent.isNotEmpty) {
        List<Map<String, dynamic>> media = await Storage.uploadVillageMedia(userId: widget.userId, media: mediaContent);
        if (media.isNotEmpty) {
          post.media = media;
          post.isUploaded = true;
          post.hasError = false;
        } else {
          post.hasError = true;
          post.isUploaded = false;
        }
        database.updateVillagePost(postId: post.id!, update: post.toMap());
      }
    }
  }
  void _dialogmessaging(String message) => AppDialog.glassDialog(context,
          customHeight: MediaQuery.sizeOf(context).height * 0.25,
          content: Container(
            height: MediaQuery.sizeOf(context).height * 0.25,
            margin: EdgeInsets.all(Dimensions.LARGE_MARGIN),
            padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextDisplay(
                  text: message,
                  fontColor: FontColor.primary,
                  fontSize: FontSize.appbar,
                  fontWeight: FontWeight.bold),
                
                SaveButton(
                  onTap: () => Navigator.pop(context),
                  text: "Ok",
                  width: double.infinity,
                ),
              ],
            )));
}
