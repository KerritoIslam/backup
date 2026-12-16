import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/custom_text_selection_controls.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/colors.dart';

import '../../../../../../../../../../../../miscellaneous/AppMethods.dart';

class StudyEditViewSecondaryTabListInput extends StatefulWidget {
  const StudyEditViewSecondaryTabListInput(
      {super.key, required this.post, required this.onChange, required this.isPublished});

  final StudyPost post;
  final Function(List<List<dynamic>>? newValue) onChange;
  final bool isPublished;

  @override
  State<StudyEditViewSecondaryTabListInput> createState() =>
      _StudyEditViewSecondaryTabListInputState();
}

class _StudyEditViewSecondaryTabListInputState extends State<StudyEditViewSecondaryTabListInput> {
  List<List<dynamic>> _listEntries = [[null, ""]];

  static String encircledNumber(int number) {
    int charCode;
    if (number >= 1 && number <= 20) {
      charCode = 9311 + number;
    } else if (number >= 21 && number <= 35) {
      charCode = 12881 + (number - 21);
    } else {
      //ends at 50
      charCode = 12977 + (number - 35);
    }

    return String.fromCharCode(charCode);
  }

  @override
  void initState() {
    if (widget.post.secondaryTabListEntries != null &&
        widget.post.secondaryTabListEntries!.isNotEmpty) {
        _listEntries = widget.post.secondaryTabListEntries ?? [[null, ""]];
    } else {
      _listEntries = [[null, ""]];
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Future<void> onTapImage(int listItemIndex) async {
      if(_listEntries[listItemIndex][0] != null) {
        setState(() {
          _listEntries[listItemIndex][0] = null;
        });
      } else {
      final imageFile = await AppMethods.importGalleryImage();
      if (imageFile == null) return;
      setState(() {
          _listEntries[listItemIndex][0] = imageFile.path;
        });
      }
    }

    return ListView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: _listEntries.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: widget.isPublished
              ? EdgeInsets.fromLTRB(
                  Dimensions.LARGE_MARGIN, 0,
                  Dimensions.LARGE_MARGIN, 8)
              : EdgeInsets.only(top: Dimensions.LARGE_MARGIN),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
                
              Expanded(
                child: widget.isPublished
                    ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            TextDisplay(
                                prefix: "${encircledNumber(index + 1)}  ",
                                text: _listEntries[index][1],
                                fontSize: FontSize.large,
                                textAlign: TextAlign.start,
                                 
                              ),
                              Spacer(),
                              Offstage(
                                offstage: _listEntries[index][0] == null ,
                                child: Padding(
                                    padding: const EdgeInsets.only(right: 8.0, top: 0.0, bottom: 8.0, left: 8.0),
                                    child: Avatar(
                                          width: 40,
                                        height: MediaQuery.of(context).size.height *
                                            Dimensions.SPU_TEXTBOX_INPUT_HEIGHT_FACTOR,
                                        sourceUrl: _listEntries[index][0] ?? "",
                                        imageSource: MediaSourceType.web,
                                      ),
                                ),
                              ),
                          ],
                        ),
                        Divider(
                          thickness: 1.2,
                          color: AppColors.black,
                          height: 4.0,
                        )
                      ],
                    )
                    : TextFormField(
                        initialValue: _listEntries[index][1],
                        maxLines: 5,
                        minLines: 1,
                        textAlign: TextAlign.left,
                        textAlignVertical: TextAlignVertical.center,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          enabledBorder: UnderlineInputBorder(
                            borderRadius: BorderRadius.zero,
                            borderSide: BorderSide(
                                color: widget.isPublished
                                    ? AppColors.white
                                    : AppColors.black), // Set underline color
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderRadius: BorderRadius.zero,
                            borderSide: BorderSide(
                                color: widget.isPublished ? AppColors.white : AppColors.black),
                          ),
                          prefix: Text("${encircledNumber(index + 1)}  "),
                          
                              ),
                        onChanged: (String newValue) {
                          setState(() {
                            int length = _listEntries.length;
                            _listEntries[index][1] = newValue;
                            widget.onChange(_listEntries.where((li) => li[1].isNotEmpty).toList());
                            if (_listEntries[length - 1][1].isNotEmpty && _listEntries.length < 50) {
                              _listEntries.add([null, ""]);
                            }
                            if (length > 1 &&
                                _listEntries[length - 2][1].isEmpty &&
                                _listEntries[length - 1][1].isEmpty) {
                              _listEntries.removeLast();
                            }
                          });
                        },
                        
                        onSaved: (newValue) => widget.onChange(_listEntries.where((li) => li[1].isNotEmpty).toList()),
                        onTapOutside: (event) => widget.onChange(_listEntries.where((li) => li[1].isNotEmpty).toList()),
                        selectionControls: CustomTextSelectionControls(
                          study: widget.post,
                          onChangeStyles: (studyPost) {},
                          allUserStudys: [],
                          userFavedStudys: [],
                          isPrimaryTab: false,
                          isNonParagraph: true,
                        ),
                      ),
              ),
              if (!widget.isPublished)
                !(_listEntries[index][0] ?? "").contains('file_picker')
                      ?  Offstage(
                        offstage: widget.isPublished,
                        child: IconButton(
                            onPressed: () async => await onTapImage(index),
                            icon: Icon(Icons.image_outlined),),
                      ) 
                      : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0,),
                        child: Avatar(
                            width: 40,
                            height: MediaQuery.of(context).size.height *
                                Dimensions.SPU_TEXTBOX_INPUT_HEIGHT_FACTOR,
                            sourceUrl: _listEntries[index][0] ?? "",
                            imageSource: MediaSourceType.file,
                            onTap: () async => await onTapImage(index),
                          ),
                      ),
            ],
          ),
        );
      },
    );
  }
}
