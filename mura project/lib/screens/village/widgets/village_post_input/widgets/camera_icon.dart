import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/bna_images.dart';
import 'package:mura/screens/village/widgets/village_post_input/functions/update_media.dart';
import 'package:mura/screens/village/widgets/village_post_input/widgets/bna/bna_creation_menu.dart';
import 'package:mura/widgets/options_menu.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/text_display.dart';

class CameraIcon extends StatefulWidget {
  const CameraIcon({super.key, required this.mediaToUpload, required this.addMedia});

  final List<Map<String, dynamic>> mediaToUpload;
  final Function(Map<String, dynamic>, String) addMedia;

  @override
  State<CameraIcon> createState() => _CameraIconState();
}

class _CameraIconState extends State<CameraIcon> {
  double xTap = 0;
  double yTap = 0;
  // final bool _hasReachedEnd = false;
  @override
  Widget build(BuildContext context) {
    List<OptionsMenuItem> listItems = [
      OptionsMenuItem(
        text: TextDisplay(
            text: AppLanguage.camera, fontColor: FontColor.primary, fontSize: FontSize.large),
        icon: Icons.camera_alt_outlined,
        onTap: () {
          updateMedia(context, mediaType: MediaType.camera, addMedia: (Map<String, dynamic> media) {
            widget.addMedia(
                media,
                media[AppConstants.type] == AppConstants.image
                    ? AppLanguage.photoAttached
                    : AppLanguage.videoAttached);
          });
        },
        isLast: false,
      ),
      OptionsMenuItem(
        text: TextDisplay(
            text: AppLanguage.upload, fontColor: FontColor.primary, fontSize: FontSize.large),
        icon: Icons.upload,
        onTap: () => updateMedia(context,
            mediaType: MediaType.images,
            addMedia: (Map<String, dynamic> media) =>
                widget.addMedia(media, AppLanguage.mediaAttached)),
        isLast: false,
      ),
      OptionsMenuItem(
        text: TextDisplay(
            text: AppLanguage.bnaShort, fontColor: FontColor.primary, fontSize: FontSize.large),
        icon: Icons.person,
        onTap: () {
          SlidingPopUp.slidingPopUpBottom(context,
              height: SlidingPopUpHeight.half,
              title: AppLanguage.bnaShort,
              child: BnaCreationMenu(
                  media: widget.mediaToUpload,
                  onBeforeAfterSelectionDone: (bnaSelections) =>
                      _onBeforeAfterSelectionDone(context, bnaSelections: bnaSelections)));
        },
        isLast: true,
      )
    ];
    return OptionsMenu(
      listItems: listItems,
      customChild: Icon(Icons.camera_alt,
          color: widget.mediaToUpload.isEmpty ? AppColors.mainAccent : AppColors.secondaryAccent,
          size: 18),
    );
  }

  _onBeforeAfterSelectionDone(context, {required BnaImages bnaSelections}) {
    final Map<String, dynamic> bnaToUpload = {};
    bnaToUpload[AppConstants.type] = AppConstants.beforeAfter;
    bnaToUpload[AppConstants.bna] = bnaSelections.toMap();
    widget.addMedia(bnaToUpload, AppLanguage.bnaAttached);
    Navigator.pop(context);
  }
}
