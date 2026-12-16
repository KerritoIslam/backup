import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class FullScreenMessagePU extends StatelessWidget {
  final String header;
  final String bodyText;
  final String buttonText;
  final Function()? onButtonTap;
  final FontColor? bodyFontcolor;
  final FontWeight? bodyFontWeight;
  final RichText? richText;

  const FullScreenMessagePU({
    required this.header,
    required this.bodyText,
    required this.buttonText,
    this.onButtonTap,
    this.bodyFontWeight,
    this.bodyFontcolor,
    this.richText,
    super.key
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: GlassContainer(
        height: MediaQuery.of(context).size.height,
        child: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    Opacity(
                      opacity: 0,
                    child: _header,
                    ),
                    Space(),
                  _body,
                    Opacity(
                      opacity: 0,
                      child: _button(context)
                    ),
                    Space(),
                  ],
                ),
              ),
              Positioned(
                bottom: 5,
                left: 0,
                right: 0,
              child: _button(context),
            ),
            _header,
          ],
        ),
      ),
    );
  }

  Widget get _header {
    return GlassContainer(
      border: Border.all(color: AppColors.transparent),
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
        child: SafeArea(
          child: AppDialog.titleBar(
            header,
            titleFontSize: FontSize.xlarge,
          ),
        ),
      ),
    );
  }

  Widget _button(BuildContext context) {
    return BaseButton(
      text: buttonText,
      onTap: () {
        Navigator.pop(context);
        onButtonTap?.call();
      },
    );
  }

  Widget get _body {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
      child: richText ??
      TextDisplay(
          text: bodyText,
          textAlign: TextAlign.justify,
          fontSize: FontSize.large,
          fontWeight: bodyFontWeight ?? FontWeight.normal,
          fontColor: bodyFontcolor ?? FontColor.black,
        )
      ); 
  }
}

class FullScreenWidgetPU extends StatelessWidget {
  final String header;
  final Function()? onButtonTap;
  final FontColor? bodyFontcolor;
  final FontWeight? bodyFontWeight;
  final Widget widget;

  const FullScreenWidgetPU({
    required this.header,
    this.onButtonTap,
    this.bodyFontWeight,
    this.bodyFontcolor,
    super.key, required this.widget
  });

@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: AppColors.transparent,
    body: GlassContainer(
      height: MediaQuery.of(context).size.height,
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(top: 100),
              child: Column(
                children: [
                  _body,
                  SizedBox(height: 50),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _headerWithBackButton(context),
          ),
        ],
      ),
    ),
  );
}


  Widget get _header {
    return GlassContainer(
      border: Border.all(color: AppColors.transparent),
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
        child: SafeArea(
          child: AppDialog.titleBar(
            header,
            titleFontSize: FontSize.xlarge,
          ),
        ),
      ),
    );
  }

Widget _headerWithBackButton(BuildContext context) {
  return GlassContainer(
    border: Border.all(color: AppColors.transparent),
    width: double.infinity,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(Icons.chevron_left, color: Colors.black),
              iconSize: 35,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            Expanded(
              child: Center(
                child: AppDialog.titleBar(
                  header,
                  titleFontSize: FontSize.xlarge,
                ),
              ),
            ),
            Opacity(
              opacity: 0,
              child: IconButton(
                icon: Icon(Icons.chevron_left),
                onPressed: null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget get _body {
    return widget;
  }
}