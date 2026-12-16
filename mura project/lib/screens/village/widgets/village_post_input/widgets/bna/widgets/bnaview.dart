import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/bna_images.dart';
import 'package:mura/widgets/beforeandafter.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';

class BnaViewer extends StatefulWidget {
  const BnaViewer({
    super.key,
    required this.bnaImages,
    this.isPosted = false,
    this.isFullScreen = false,
    this.onDoubleTap
  });

  final BnaImages bnaImages;
  final bool isPosted;
  final bool isFullScreen;
  final VoidCallback? onDoubleTap;

  @override
  State<BnaViewer> createState() => _BnaViewerState();
}

class _BnaViewerState extends State<BnaViewer> {
  bool _showDateTimes = false;
  late BnaImages bnaImages;

  @override
  void initState() {
    bnaImages = widget.bnaImages;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
        rounding:BorderRadius.zero,
        child: TappableContainer(
            onDoubleTap: () => widget.isFullScreen ? Navigator.pop(context)
                : widget.onDoubleTap?.call(),
            height: MediaQuery.of(context).size.height,
            color: AppColors.transparent,
            child: Stack(
                children:[
                  BeforeAfterImage(
                    bnaImages: bnaImages,
                    width: MediaQuery.sizeOf(context).width,
                    beforeImage:  File(bnaImages.beforeImage!).existsSync()
                        ? Image.file(File(bnaImages.beforeImage!), fit: BoxFit.cover)
                        : Image.network(bnaImages.beforeImage!, fit: BoxFit.cover),
                    afterImage: File(bnaImages.afterImage!).existsSync()
                        ? Image.file(File(bnaImages.afterImage!), fit: BoxFit.cover)
                        : Image.network(bnaImages.afterImage!, fit: BoxFit.cover),
                    onInteractStart: () => setState(() => _showDateTimes = true),
                    onInteractEnd: () => setState(() => _showDateTimes = false),
                    isFullScreen: widget.isFullScreen,
                  ),
                  if (!_showDateTimes && !widget.isPosted)
                    SafeArea(
                        child: Align(
                            alignment: Alignment.topLeft,
                            child: Padding(
                                padding: EdgeInsets.only(top: Dimensions.XLARGE_MARGIN, left: Dimensions.NORMAL_MARGIN),
                                child: TappableIcon(
                                  Icons.arrow_back_rounded,
                                  size: 30,
                                  color: AppColors.white,
                                  onTap: () => Navigator.pop(context),
                                )
                            )
                        )
                    )
                ]
            )
        )
    );
  }
}
