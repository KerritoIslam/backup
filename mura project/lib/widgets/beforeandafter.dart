import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/bna_images.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';

/// BeforeAfterImage is a class to create a slider to have a before and after
/// image effect.
///
/// It requires two variables [beforeImage] and [afterImage].
/// [beforeImage] is placed on top of [afterImage]
///
/// It can be customised with the options below:
///
///   * [dividerThickness] is the width of the divider.
///   Default value is 5.0
///
///   * [dividerColor] is the color of the divider.
///   Default value is [Colors.black12]
///
///
class BeforeAfterImage extends StatefulWidget {
  const BeforeAfterImage(
      {super.key,
      required this.beforeImage,
      required this.afterImage,
      this.dividerThickness = 10.0,
      this.onInteractStart,
      this.onInteractEnd,
      required this.bnaImages,
      required this.isFullScreen,
      required this.width});

  final Image beforeImage;
  final Image afterImage;
  final BnaImages bnaImages;
  final double dividerThickness;
  final VoidCallback? onInteractStart;
  final VoidCallback? onInteractEnd;
  final bool isFullScreen;
  final double width;

  @override
  State<BeforeAfterImage> createState() => BeforeAfterImageState();
}

class BeforeAfterImageState extends State<BeforeAfterImage>
    with SingleTickerProviderStateMixin {
  static const fullScreenPercentage = 1.0;
  double initialWidthPercentage = 0.5;
  double dxValue = 0.0;
  bool isInitState = true;
  bool _canShowArrows = true;
  bool isDoubleview = false;
  late final ScrollController _scrollController;

  @override
  void initState() {
    _scrollController = ScrollController(initialScrollOffset: widget.width * 0.55);
    _scrollController.addListener(() {
      setState(() {
        onSliderMove(_scrollController.offset, widget.width);
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isInitState && !widget.isFullScreen) {
      dxValue = widget.width / 2;
    }
    return isDoubleview
        ? _sidePreview()
        : _sliderPreview(context);
  }

  GestureDetector _sliderPreview(BuildContext context) {
    return GestureDetector(
          onTap: () {
            setState(() {
              onSliderMove(widget.width * 0.5, widget.width);
              isDoubleview = true;
            });
          },
          onHorizontalDragUpdate: (DragUpdateDetails details) {
            setState(() {
              onSliderMove(details.globalPosition.dx, widget.width);
            });
          },
          onHorizontalDragStart: (details) => setState(() {
                _canShowArrows = false;
                widget.onInteractStart?.call();
              }),
          onHorizontalDragEnd: (details) => setState(() {
                _canShowArrows = true;
                widget.onInteractEnd?.call();
              }),
          onTapDown: (details) => setState(() {
                _canShowArrows = false;
                widget.onInteractStart?.call();
              }),
          onTapUp: (details) => setState(() {
                _canShowArrows = true;
                widget.onInteractEnd?.call();
              }),
        child: Stack(children: [
            _photoBox(widget.width, isBefore: true),
            _photoBox(widget.width),
            _transformedCenterpiece(
              widget.width,
              alignment: Alignment.bottomCenter,
              child: GlassContainer(
                height: MediaQuery.of(context).size.height,
                width: widget.dividerThickness,
                border: Border.all(color: AppColors.transparent),
              )
            ),
            _transformedCenterpiece(
              widget.width,
              alignment: Alignment.bottomCenter,
              bottomPadding: true,
              child: (_canShowArrows)
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.arrow_left, color: AppColors.white, size: 30),
                        sp.Space(),
                        Icon(Icons.arrow_right, color: AppColors.white, size: 30),
                      ],
                    )
                  : SizedBox.shrink(),
          )
        ]
      )
  );
  }

  GestureDetector _sidePreview() {
    return GestureDetector(
          onTap: () {
            setState(() {
              onSliderMove(widget.width * 0.5, widget.width);
              isDoubleview = false;
            });
          },
          child: Center(
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Stack(
                    children: [
                      SizedBox(
                        width: widget.width,
                        child: widget.beforeImage),
                      _dateText(widget.width, isBefore: true)
                    ],
                  ),
                  Stack(
                    children: [
                      SizedBox(
                        width: widget.width,
                        child: widget.afterImage),
                      _dateText(widget.width, isBefore: false)
                    ],
                  )
                ],
              ),
            ),
          ),
        );
  }

  Widget _photoBox(double width, {bool isBefore = false}) {
    bool hasDate = isBefore
        ? widget.bnaImages.beforeDate != null ||
            widget.bnaImages.beforeTime != null
        : widget.bnaImages.afterDate != null ||
            widget.bnaImages.afterTime != null;
    return Align(
      alignment: isBefore ? Alignment.topLeft : Alignment.topRight,
      child: ClipRect(
          child: Align(
              alignment: isBefore ? Alignment.topLeft : Alignment.topRight,
              widthFactor: isBefore ? 1 - _rightSideWidth : _rightSideWidth,
              child: Stack(
                children: [
                  SizedBox(
                    width: width,
                    height: MediaQuery.of(context).size.height,
                    child: isBefore ? widget.beforeImage : widget.afterImage,
                  ),
                  if (hasDate)
                    _dateText(width, isBefore: isBefore),
                ],
              ))),
    );
  }

  Widget _transformedCenterpiece(double width, {required Widget child, required Alignment alignment, bool bottomPadding = false}) {
    return Transform(
      transform: Matrix4.translationValues(dxValue - width / 2, 0.0, 0.0),
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: bottomPadding ? EdgeInsets.only(bottom: Dimensions.LARGE_MARGIN) : EdgeInsets.all(0),
          child: child
        )
      ),
    );
  }

  void onSliderMove(double xCoordinate, double width) {
    dxValue = xCoordinate;
    initialWidthPercentage = xCoordinate / width;
    isInitState = false;
  }

  double get _rightSideWidth => fullScreenPercentage - initialWidthPercentage;

  Widget _dateText(double width, {required bool isBefore}) {
    String text = "";
    if (isBefore) {
      if (widget.bnaImages.beforeDate != null) {
        text = widget.bnaImages.beforeDate!.bnaDate.toUpperCase();
      }
      if (widget.bnaImages.beforeTime != null) {
        text = _formattedTod(widget.bnaImages.beforeTime!);
      }
    } else {
      if (widget.bnaImages.afterDate != null) {
        text = widget.bnaImages.afterDate!.bnaDate.toUpperCase();
      }
      if (widget.bnaImages.afterTime != null) {
        text = _formattedTod(widget.bnaImages.afterTime!);
      }
    }
    double left = 0, right = 0, position, margin = 40;
    
    if (isDoubleview) {
      right = widget.width * 0.5 - dxValue;
      if (right < 0) {
        right = 0;
      }
      if (right > widget.width * 0.425 ) {
        right = widget.width * 0.425;
      }
      left = dxValue - widget.width * 0.5;
      if (left > widget.width * 0.425 ) {
        left = widget.width * 0.425;
      }
      if (left < 0) {
        left = 0;
      }
    } else {
      position = dxValue - (width / 2);
      if (position < 0) {
        right = position * -1 - margin;
        right = (right < 0) ? 0 : right;
      } else {
        left = position - margin;
        left = (left < 0) ? 0 : left;
    }
    }
    return Positioned(
        bottom: 0,
        right: isDoubleview ? isBefore ? right : null : !isBefore ? right : null,
        left: isDoubleview ? !isBefore ? left : null : isBefore ? left : null,
        child: GlassContainer(
            padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
            rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
            child: TextDisplay(
              text: text,
              fontColor: FontColor.white,
              fontWeight: FontWeight.bold,
              fontSize: FontSize.large,
            )));
  }

  String _formattedTod(TimeOfDay time) {
    DateTime now = DateTime.now();
    DateTime tod =
        DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return tod.formattedTime;
  }
}
