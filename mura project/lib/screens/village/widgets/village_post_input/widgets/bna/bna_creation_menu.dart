import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/bna_images.dart';
import 'package:mura/screens/village/widgets/village_post_input/widgets/bna/widgets/bnaview.dart';
import 'package:mura/screens/village/widgets/village_post_input/widgets/bna/widgets/date_display.dart';
import 'package:mura/screens/village/widgets/village_post_input/widgets/bna/widgets/date_time_buttons.dart';
import 'package:mura/screens/village/widgets/village_post_input/widgets/bna/widgets/photo_display.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';

import '../../../../../../widgets/buttons.dart';

enum BeforeOrAfterImage { before, after }

class BnaCreationMenu extends StatefulWidget {
  const BnaCreationMenu({super.key, required this.onBeforeAfterSelectionDone, required this.media});

  final void Function(BnaImages) onBeforeAfterSelectionDone;
  final List<Map<String, dynamic>> media;

  @override
  State<BnaCreationMenu> createState() => _BnaCreationMenuState();
}

class _BnaCreationMenuState extends State<BnaCreationMenu> {
  BnaImages bnaImagesObject = BnaImages();
  DateOrTime _dateOrTime = DateOrTime.date;

  @override
  void initState() {
    if (widget.media.length == 1) {
      final medium = widget.media.first;
      if (medium[AppConstants.type] == AppConstants.beforeAfter) {
        bnaImagesObject.beforeImage = medium[AppConstants.before];
        bnaImagesObject.afterImage = medium[AppConstants.after];
        bnaImagesObject.beforeDate = medium[AppConstants.startDate];
        bnaImagesObject.afterDate = medium[AppConstants.endDate];
        bnaImagesObject.beforeTime = medium[AppConstants.startTime];
        bnaImagesObject.afterTime = medium[AppConstants.endTime];
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double imageSize = MediaQuery.of(context).size.width * .38;
    return Expanded(
        child: Stack(
      alignment: AlignmentDirectional.topCenter,
      clipBehavior: Clip.none,
      children: [
        Column(children: [
          Space(spacing: Spacing.large),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  _beforeImage(imageSize),
                  _beforeDate(imageSize),
                  Space(spacing: Spacing.large),
                  if (bnaImagesObject.beforeImage != null && bnaImagesObject.afterImage != null)
                    _previewButton(),
                  if (bnaImagesObject.beforeImage == null || bnaImagesObject.afterImage == null)
                    SizedBox(height: 50)
                ],
              ),
              Space(spacing: Spacing.large),
              Column(
                children: [
                  _afterImage(imageSize),
                  _afterDate(imageSize),
                  Space(spacing: Spacing.large),
                  if (_validate) _doneButton(),
                  if (!_validate) SizedBox(height: 50)
                ],
              ),
            ],
          ),
        ]),
        DateTimeButtons(
            dateOrTime: _dateOrTime,
            onChange: (DateOrTime dot) {
              setState(() {
                _dateOrTime = dot;
                bnaImagesObject.beforeDate = null;
                bnaImagesObject.afterDate = null;
                bnaImagesObject.beforeTime = null;
                bnaImagesObject.afterTime = null;
              });
            }),
      ],
    ));
  }

  Widget _beforeImage(double imageSize) => PhotoDisplay(
      image: bnaImagesObject.beforeImage != null ? File(bnaImagesObject.beforeImage!) : null,
      imageSize: imageSize,
      hintText: AppLanguage.before,
      onTap: () => _pickImage(source: ImageSource.gallery, imageNo: BeforeOrAfterImage.before),
      onRemove: () => setState(() => bnaImagesObject.beforeImage = null));

  Widget _beforeDate(double imageSize) => Column(
        children: [
          Space(
            spacing: Spacing.large,
          ),
          DateTimeDisplay(
            imageSize: imageSize,
            dateOrTime: _dateOrTime,
            onDateOrTimeSelected: (dynamic dt) =>
                _onDateOrTimeSelected(dt, BeforeOrAfterImage.before),
          )
        ],
      );

  Widget _previewButton() => VillageCommonButton(
        onTap: () => AppDialog.glassDialog(context,
          fullScreen: true,
          useSafeArea: false,
          content: BnaViewer(
              bnaImages: bnaImagesObject,
              isFullScreen: true,
            )),
        backgroundColor: Colors.yellowAccent,
        textColor: AppColors.black,
        textLabel: AppLanguage.preview,
      );

  Widget _afterImage(double imageSize) => PhotoDisplay(
      image: bnaImagesObject.afterImage != null ? File(bnaImagesObject.afterImage!) : null,
      imageSize: imageSize,
      hintText: AppLanguage.after,
      onTap: () => _pickImage(source: ImageSource.gallery, imageNo: BeforeOrAfterImage.after),
      onRemove: () => setState(() => bnaImagesObject.afterImage = null));

  Widget _afterDate(double imageSize) => Column(
        children: [
          Space(
            spacing: Spacing.large,
          ),
          DateTimeDisplay(
            imageSize: imageSize,
            dateOrTime: _dateOrTime,
            onDateOrTimeSelected: (dynamic dt) =>
                _onDateOrTimeSelected(dt, BeforeOrAfterImage.after),
          )
        ],
      );

  Widget _doneButton() => VillageCommonButton(
        onTap: () => _onDone(),
        backgroundColor: Colors.blue,
        textColor: AppColors.black,
        textLabel: AppLanguage.done,
      );

  Future _pickImage({required ImageSource source, required BeforeOrAfterImage imageNo}) async {
    final image = await AppMethods.importImage(source: source);
    if (image != null) {
      setState(() {
        if (imageNo == BeforeOrAfterImage.before) {
          bnaImagesObject.beforeImage = image.path;
        } else {
          bnaImagesObject.afterImage = image.path;
        }
      });
    }
  }

  void _onDateOrTimeSelected(dynamic dateOrTime, BeforeOrAfterImage boa) {
    switch (boa) {
      case BeforeOrAfterImage.before:
        setState(() => dateOrTime is DateTime
            ? bnaImagesObject.beforeDate = dateOrTime
            : bnaImagesObject.beforeTime = dateOrTime);
        return;
      case BeforeOrAfterImage.after:
        setState(() => dateOrTime is DateTime
            ? bnaImagesObject.afterDate = dateOrTime
            : bnaImagesObject.afterTime = dateOrTime);
        return;
    }
  }

  bool get _validate =>
      bnaImagesObject.beforeImage != null &&
      bnaImagesObject.afterImage != null &&
      ((bnaImagesObject.beforeDate != null && bnaImagesObject.afterDate != null) ||
          (bnaImagesObject.beforeTime != null && bnaImagesObject.afterTime != null));

  void _onDone() {
    // ignore: curly_braces_in_flow_control_structures
    if (bnaImagesObject.beforeDate != null && bnaImagesObject.afterDate != null) if (bnaImagesObject
        .beforeDate!
        .isAfter(bnaImagesObject.afterDate!)) {
      AppDialog.messageDialog(context, message: AppLanguage.afterDateisBeforeBeforeDateError);
      return;
    }
    widget.onBeforeAfterSelectionDone(bnaImagesObject);
  }
}
