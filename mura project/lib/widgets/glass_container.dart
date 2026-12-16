import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';

import '../miscellaneous/constants/dimensions.dart';

class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    this.child,
    this.width,
    this.height,
    this.onTap,
    this.rounding = const BorderRadius.all(Radius.circular(10)),
    this.padding = EdgeInsets.zero,
    this.isCircle = false,
    this.showSplash = false,
    this.alternateColor,
    this.noGradient = false,
    this.border,
    this.opacity = 0.4,
    this.margin,
    this.circularRadius = 0,
  });
  final Widget? child;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final EdgeInsets padding;
  final BorderRadius rounding;
  final bool isCircle;
  final bool showSplash;
  final BoxBorder? border;
  final Color? alternateColor;
  final bool noGradient;
  final double opacity;
  final EdgeInsets? margin;
  final double circularRadius;

  @override
  Widget build(BuildContext context) {
    double opacityBottomRight = 0.0;
    double backgroundBlur = 10;
    double layerBlur = 4;
    double opacityTopLeft = opacity;
    if (noGradient) opacityBottomRight = opacity;
    return InkWell(
      onTap: onTap,
      splashColor: !showSplash ? Colors.transparent : AppColors.inkSplash,
      child: ClipRRect(
        borderRadius: rounding,
        child: BackdropFilter(
          filter:
              ImageFilter.blur(sigmaX: backgroundBlur, sigmaY: backgroundBlur),
          child: Container(
            width: width,
            height: height,
            padding: padding,
            margin: margin,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: isCircle ? null : rounding,
              border: border ?? Border.all(width: 0, color: AppColors.white),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (alternateColor ?? AppColors.glassColor)
                      .withOpacity(opacityTopLeft),
                  (alternateColor ?? AppColors.glassColor)
                      .withOpacity(opacityBottomRight),
                ],
              ),
            ),
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: layerBlur, sigmaY: layerBlur),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionContainer extends StatelessWidget {
  final Widget? child;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final EdgeInsets padding;
  final BorderRadius? rounding;
  final bool isCircle;
  final bool showSplash;
  final double? borderWidth;
  final Color? alternateColor;
  final Color? boxShadowColor;
  final BoxBorder? boxBorder;

  const SectionContainer(
      {super.key,
      this.child,
      this.width,
      this.height,
      this.onTap,
      this.rounding,
      this.padding = EdgeInsets.zero,
      this.isCircle = false,
      this.showSplash = false,
      this.borderWidth,
      this.alternateColor,
      this.boxShadowColor,
      this.boxBorder});

  @override
  Widget build(BuildContext context) {
    double backgroundBlur = 5;
    double layerBlur = 1;

    BorderRadiusGeometry borderRadius = !isCircle
        ? BorderRadius.zero
        : rounding ??
            BorderRadius.all(
              Radius.circular(Dimensions.CARD_ROUNDING),
            );

    return InkWell(
      onTap: onTap,
      splashColor: !showSplash ? Colors.transparent : AppColors.inkSplash,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter:
              ImageFilter.blur(sigmaX: backgroundBlur, sigmaY: backgroundBlur),
          child: Container(
            width: width,
            height: height,
            padding: padding,
            decoration: BoxDecoration(
              color: alternateColor ?? AppColors.white.withOpacity(0.0),
              shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: borderRadius,
              border: boxBorder ??
                  Border.all(width: borderWidth ?? 1, color: AppColors.white),
              boxShadow: [
                BoxShadow(
                  color: boxShadowColor ?? Colors.white,
                  blurRadius: 25.0,
                )
              ],
            ),
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: layerBlur, sigmaY: layerBlur),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassCircle extends StatelessWidget {
  const GlassCircle(
      {super.key,
      this.child,
      this.diameter,
      this.onTap,
      this.padding = EdgeInsets.zero});
  final Widget? child;
  final VoidCallback? onTap;
  final double? diameter;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      onTap: onTap,
      padding: padding,
      isCircle: true,
      height: diameter,
      width: diameter,
      child: child,
    );
  }
}

class TabBarGlass extends StatelessWidget {
  TabBarGlass({super.key, this.child, height})
      : height = height ?? Dimensions.TABBAR_HEIGHT;
  final Widget? child;
  final double height;
  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      height: height,
      rounding: BorderRadius.all(Radius.zero),
      child: child,
    );
  }
}

class FlexibleGlass extends StatefulWidget {
  final Function? onTap;
  final BorderRadius rounding;
  final Widget? child;
  final double? height;
  final double? expandedHeight;
  final Duration expansionDuration;
  final bool expansionDisabled;

  const FlexibleGlass({
    super.key,
    this.child,
    this.onTap,
    this.rounding = const BorderRadius.all(Radius.circular(10)),
    this.height,
    this.expandedHeight,
    this.expansionDuration = const Duration(milliseconds: 500),
    this.expansionDisabled = false,
  });

  @override
  State<FlexibleGlass> createState() => _FlexibleGlassState();
}

class _FlexibleGlassState extends State<FlexibleGlass> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    bool nullHeight = (!expanded && widget.height == null) ||
        (expanded && widget.expandedHeight == null);
    return AnimatedContainer(
      curve: Curves.fastOutSlowIn,
      duration: widget.expansionDuration,
      height: !expanded ? widget.height : widget.expandedHeight,
      width: MediaQuery.sizeOf(context).width,
      child: GlassContainer(
        onTap: () {
          if (!widget.expansionDisabled) {
            setState(() {
              expanded = !expanded;
            });
            if (widget.onTap != null) {
              widget.onTap!(expanded);
            }
          }
        },
        showSplash: true,
        rounding: widget.rounding,
        height: nullHeight ? null : double.infinity,
        child: widget.child,
      ),
    );
  }
}
