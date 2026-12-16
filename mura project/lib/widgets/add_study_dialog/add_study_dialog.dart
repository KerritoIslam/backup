import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/add_study_dialog/add_study_tabs.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/input_fields/search_box_input.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class AddStudysDialog extends StatefulWidget {
  const AddStudysDialog({
    super.key,
    this.onStudyTap,
    this.allUserStudys,
    this.selectedAllStudys,
    this.selectedAllStudysAsStrings,
    this.studysListFuture,
    this.userFavedStudys,
    this.selectedFavedStudys,
    this.onSubmit,
    this.onCreateProgramSpu = false,
  });

  final Function(StudyPost)? onStudyTap;
  final List<StudyPost>? allUserStudys;
  final List<StudyPost>? selectedAllStudys;
  final List<String>? selectedAllStudysAsStrings;
  final Future? studysListFuture;
  final List<StudyPost>? userFavedStudys;
  final List<StudyPost>? selectedFavedStudys;
  final Function(List<StudyPost>)? onSubmit;
  final bool onCreateProgramSpu;

  @override
  State<AddStudysDialog> createState() => _AddStudysDialogState();
}

class _AddStudysDialogState extends State<AddStudysDialog> with TickerProviderStateMixin {
  late TabController _controller;
  late final TextEditingController _searchController;
  List<StudyPost> _selectedAllStudys = [];
  List<StudyPost> _selectedFaveStudys = [];
  List<StudyPost> _allUserStudys = [];
  List<StudyPost> _userFavedStudys = [];

  @override
  void initState() {
    _controller = TabController(length: 2, vsync: this);
    _searchController = TextEditingController();
    if (widget.selectedAllStudys != null) {
      _selectedAllStudys = widget.selectedAllStudys!;
    }
    if (widget.userFavedStudys != null && widget.selectedFavedStudys != null) {
      _selectedFaveStudys = widget.selectedFavedStudys!;
    }
    if (widget.allUserStudys != null) {
      _allUserStudys = widget.allUserStudys!;
    }
    if (widget.userFavedStudys != null) {
      _userFavedStudys = widget.userFavedStudys!;
    }
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.allUserStudys == null && widget.studysListFuture != null) {
      return FutureBuilder(
        future: widget.studysListFuture,
        builder: (BuildContext context, AsyncSnapshot snapshot) {
          if (!snapshot.hasData) {
            return  LoadingIndicator();
          } else {
            List<QueryDocumentSnapshot> documentList = (snapshot.data as QuerySnapshot).docs;
            // if (documentList == null) return Container();
            List<Map<String, dynamic>> documentMaps = [];
            for (QueryDocumentSnapshot element in documentList) {
                Map<String, dynamic> elementData = (element.data() ?? {}) as Map<String, dynamic>;
                elementData[AppConstants.id] = element.id;
                documentMaps.add(elementData);
            }
            List<StudyPost> studysList = documentMaps.map((study) => StudyPost.fromMap(study)).toList();
            if (widget.selectedAllStudysAsStrings != null) {
              _selectedAllStudys = studysList.where((study) => widget.selectedAllStudysAsStrings!.contains(study.id!)).toList();
            }
            return _listView(studysList);
            }
          }
        );
    } else {
      if (widget.userFavedStudys != null) {
        return Column(
          children: [
            SearchBoxInput(
              controller: _searchController,
              hint: AppLanguage.searchStudys,
              border: OutlineInputBorderExtension.thickWhiteOutlineBorder,
              onChanged: (String text) {
                setState(() {
                  _allUserStudys = _filterByTitle(widget.allUserStudys!);
                  _userFavedStudys = _filterByTitle(widget.userFavedStudys!);
                });
              },
            ),
            Expanded(
              child: AddStudysDialogTabs(
                yoursTab: _listView(_allUserStudys),
                favedTab: _listView(_userFavedStudys, published: false),
                controller: _controller,
              )
            ),
            Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: Row(
                children: [
                  Expanded(
                    child: BaseButton(
                      text: AppLanguage.reference,
                      onTap: () {
                        if (widget.onSubmit != null) {
                          widget.onSubmit!(_selectedAllStudys + _selectedFaveStudys);
                          Navigator.pop(context);
                          FocusScope.of(context).unfocus();
                          AppMethods.showToast(context, message: AppLanguage.textCited);
                        }
                      }
                    ),
                  ),
                  Space(),
                  Expanded(
                    child: CancelButton()
                  )
                ],    
              )
            )
          ]
        );
      } else {
        return _listView(_allUserStudys);
      }
    }
  }

  Widget _listView(List<StudyPost> studysList, {bool published = true}) {
    if (studysList.isEmpty) {
      return widget.onCreateProgramSpu 
        ? _youHaventCreatedAStudy
        : TextDisplay(
            text: AppLanguage.noStudysPublishedFavedMessage(faved: !published),
            fontSize: FontSize.large,
          );
    } else {
      return ListView.builder(
        shrinkWrap: true,
        itemCount: studysList.length,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              border: Border.symmetric(
                  horizontal: BorderSide(
                    color:  _isSelected(studysList[index].id!) ? AppColors.mainAccent : AppColors.thickWhiteBorder,
                    width: AppConstants.thickWhiteBorderWidth/2,
                  ),
                  vertical: BorderSide(
                    color:  _isSelected(studysList[index].id!) ? AppColors.mainAccent : AppColors.thickWhiteBorder,
                    width: AppConstants.thickWhiteBorderWidth,
                  ),
                ),
              // borderRadius: BorderRadiusExtension.thickBorderRadius
            ),
            child: ListTile(
              title: TextDisplay(text: studysList[index].title, fontColor: _isSelected(studysList[index].id!) ? FontColor.white : FontColor.deepBlue, fontWeight: FontWeight.bold,),
              onTap: () {
                widget.onStudyTap != null ? widget.onStudyTap!(studysList[index]) : null;
                setState(() {
                  if (widget.userFavedStudys == null || _controller.index == 0) {
                    if (_selectedAllStudys.map((study) => study.id).contains(studysList[index].id!)) {
                      _selectedAllStudys.removeWhere((e) => e.id == studysList[index].id!);
                    } else {
                      _selectedAllStudys.add(studysList[index]);
                    }
                  } else {
                    if (_selectedFaveStudys.map((study) => study.id).contains(studysList[index].id!)) {
                      _selectedFaveStudys.removeWhere((e) => e.id == studysList[index].id!);
                    } else {
                      _selectedFaveStudys.add(studysList[index]);
                    }
                  }
                });
              },
              tileColor: _isSelected(studysList[index].id!) ? AppColors.mainAccent : AppColors.transparent,
              textColor: AppColors.white,
            ),
          );
        },
      );    
    }
  }

  Widget get _youHaventCreatedAStudy {
    return Column(
      children: const [
        Space(spacing: Spacing.xxxlarge,),
        Space(spacing: Spacing.xxxlarge,),
        Space(spacing: Spacing.xxxlarge,),
        TextDisplay(
          text: AppLanguage.youHaventCreatedAStudy,
          fontColor: FontColor.deepBlue,
          fontSize: FontSize.large,
          fontWeight: FontWeight.bold,
        ),
        Spacer()
      ],
    );
  }

  List<StudyPost> _filterByTitle(List<StudyPost> studys) => 
    studys.where((e) => e.title.toLowerCase().contains(_searchController.text.toLowerCase())).toList();

  bool _isSelected(String id) {
    if (widget.userFavedStudys == null || _controller.index == 0) {
      if (_selectedAllStudys.map((study) => study.id).contains(id)) {
        return true;
        // return AppColors.mainAccent;
      } 
    } else {
      if (_selectedFaveStudys.map((study) => study.id).contains(id)) {
        return true;
      } 
    }
    return false;
    // return AppColors.mainDark;
  }
}