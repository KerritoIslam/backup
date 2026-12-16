import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/sesh_dialog_content/widgets/sesh_virtual_password.dart';
import 'package:mura/widgets/sesh_program_location_chooser.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/border_labelled_box.dart';

class LocationRow extends StatefulWidget {
  const LocationRow({
    super.key,
    required this.textEditingController,
    required this.passwordController,
    required this.sesh,
    required this.onChangedSesh, 
    required this.formKey, 
    required this.autovalidateMode, 
    required this.disableAutoValidation, 
    required this.originalLink, 
    required this.setOriginalLink, 
  });
  final Function(String value) setOriginalLink;
  final String originalLink;
  final Function() disableAutoValidation;
  final TextEditingController textEditingController;
  final TextEditingController passwordController;
  final GlobalKey<FormState> formKey;
  final AutovalidateMode autovalidateMode;
  final Sesh sesh;
  final Function(Sesh) onChangedSesh;

  @override
  State<LocationRow> createState() => _LocationRowState();
}

class _LocationRowState extends State<LocationRow> {

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Column(
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width*0.89,
              child: BorderLabelledBox(
                title: AppLanguage.location,
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: SeshProgramLocationChooser(
                        onChangedSeshProgram: (dynamic seshProgram){
                          widget.onChangedSesh(seshProgram);
                          },
                        setOriginalLink : widget.setOriginalLink,
                        originalLink: widget.originalLink,
                        textEditingController: widget.textEditingController,
                        seshProgram: widget.sesh, 
                        onSelected: (Map<String, dynamic> value){
                          widget.sesh.location = value[AppConstants.location];
                          widget.sesh.address = value[AppConstants.address];
                          widget.onChangedSesh(widget.sesh);
                        }
                      ),
                    ),
                    sp.Space(spacing: sp.Spacing.small,),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if(widget.sesh.isVirtual)
                         SeshProgramVirtualPassword(
                          sesh: widget.sesh,
                          onChangedSesh: widget.onChangedSesh,
                          formKey: widget.formKey,
                          autovalidateMode: widget.autovalidateMode,
                        ),
                        Spacer(),
                        GestureDetector(
                            onTap: (){
                              widget.sesh.isVirtual = !widget.sesh.isVirtual;
                              widget.onChangedSesh(widget.sesh);
                              widget.disableAutoValidation();
                            },
                            child: Container(
                              padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: !widget.sesh.isVirtual?AppColors.thickWhiteBorder : AppColors.mainAccent,
                                  width: AppConstants.thickWhiteBorderWidth,
                                ),
                                borderRadius: BorderRadiusExtension.thickBorderRadius,
                                color: !widget.sesh.isVirtual? Colors.transparent : AppColors.mainAccent,
                              ),
                              child: TextDisplay(
                              text: AppLanguage.onlyVirtual, 
                              fontSize: FontSize.normal, 
                              fontColor: widget.sesh.isVirtual? FontColor.white : FontColor.darkest,
                              fontWeight: FontWeight.bold
                              ),
                            ),
                        )
                      ],
                    )
                  ],
                ),
              ),
            ),
          ]
        ),
      ],
    );
  }
}

