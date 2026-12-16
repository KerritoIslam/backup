import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/folder.dart';
import 'package:mura/objects/recent_read_view.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/dropdowns/widgets/list_item.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/dropdowns/widgets/new_folder_input.dart';
import 'package:mura/widgets/checkbox.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/buttons.dart';

import '../../../../../../../controllers/app_preferences.dart';

class ProfileVideoStudyDropdownDialogContent extends StatefulWidget {
  const ProfileVideoStudyDropdownDialogContent(
      {super.key,
      required this.listItems,
      required this.isPrograms,
      this.videoStudy,
      this.onFoldersChanged,
      this.onProgramsChanged,
      this.selectedProgramIds,
      this.selectedFolderIds,
      required this.userInfo,
      this.mainPageSort = false,
      this.onFilterFolderIdSelect,
      this.onFilterFolderNonIdSelect,
      required this.profileVideoStudyType,
      this.recentlyViewedVideoStudys});

  final List<dynamic> listItems;
  final bool isPrograms;
  final VideoStudy? videoStudy;
  final Function(VideoStudy)? onFoldersChanged;
  final Function(bool, bool, List<String>)? onProgramsChanged;
  final List<String>? selectedProgramIds;
  final List<String>? selectedFolderIds;
  final UserInfo? userInfo;
  final bool mainPageSort;
  final Function(String)? onFilterFolderIdSelect;
  final Function(ProfileVideoStudyNonIdFolderFilter)? onFilterFolderNonIdSelect;
  final ProfileVideoStudyType profileVideoStudyType;
  final List<RecentReadView>? recentlyViewedVideoStudys;

  @override
  State<ProfileVideoStudyDropdownDialogContent> createState() =>
      _ProfileVideoStudyDropdownDialogContentState();
}

class _ProfileVideoStudyDropdownDialogContentState
    extends State<ProfileVideoStudyDropdownDialogContent> {
  late Database database;
  List<String> _selectedProgramIds = [];
  List<String> _selectedFolderIds = [];
  bool _isPublic = false;
  bool _isPrivate = false;
  List<dynamic> _listItems = [];
  bool _hasReachedEnd = false;
  bool profileBelongsToUser = false;
  double _listItemHeight = 50;
  bool _editEnabled = false;
  final BorderSide _borderSide =
      BorderSide(width: 1, color: AppColors.feintDark);
  List<TextEditingController> _controllers = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    if (widget.videoStudy != null) {
      _isPublic = widget.videoStudy!.isPublic;
      _isPrivate = widget.videoStudy!.isPrivate;
    }
    _selectedProgramIds = widget.selectedProgramIds ?? [];
    _selectedFolderIds = widget.selectedFolderIds ?? [];
    _listItems = widget.listItems;
    if (!widget.isPrograms) {
      _controllers = List.generate(
          _listItems.length,
          (index) =>
              TextEditingController(text: (_listItems[index] as Folder).name));
    }
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _listItemHeight = MediaQuery.of(context).size.height * .045;
    UserModel userModel = UserModel.of(context);
    database = Database(userId: widget.userInfo?.userId ?? "");
    profileBelongsToUser = userModel.userId == widget.userInfo?.userId;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (profileBelongsToUser && widget.mainPageSort) ...[
        Visibility(
          visible: !_editEnabled,
          child: Align(
            alignment: Alignment.centerLeft,
            child: TappableText(
                text: AppLanguage.editFolders,
                fontSize: FontSize.small,
                fontColor: FontColor.primary,
                onTap: () {
                  setState(() {
                    _editEnabled = !_editEnabled;
                  });
                }),
          ),
        ),
        _folderInput,
      ],
      Flexible(
          child: NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification scrollInfo) {
                if (scrollInfo.metrics.pixels >
                    scrollInfo.metrics.maxScrollExtent - 10) {
                  setState(() => _hasReachedEnd = true);
                } else {
                  setState(() => _hasReachedEnd = false);
                }
                return false;
              },
              child: ListView.builder(
                controller: _scrollController,
                shrinkWrap: true,
                itemCount: _listItems.length + _addOns.length,
                itemBuilder: (context, index) {
                  if (index < _listItems.length) {
                    return _basicListItem((_listItems.length - 1) - index);
                  } else {
                    return _addOns[
                        (_addOns.length - 1) - index + _listItems.length];
                  }
                },
              ))),
      Padding(
        padding: EdgeInsets.zero,
        child: Align(
          alignment: Alignment.center,
          child: Column(
            children: [
              Visibility(
                visible: !_hasReachedEnd,
                child: Icon(Icons.arrow_drop_down),
              ),
              Visibility(
                visible: _editEnabled,
                child: SaveButton(
                    width: 100,
                    height: 35,
                    size: FontSize.normal,
                    text: AppLanguage.saveEdit,
                    onTap: () {
                      Future<String?> getSelectedFilter() async {
                        String? value =
                            await AppPreferences.getProfileStudyFolderFilter();
                        return value;
                      }

                      getSelectedFilter().then((value) {
                        if (_listItems
                            .indexWhere(
                                (folder) => folder.id == getSelectedFilter())
                            .isNegative) {
                          widget.onFilterFolderNonIdSelect!(
                              ProfileVideoStudyNonIdFolderFilter.all);
                        }
                      });

                      _databaseUpdateUserFolders();
                      setState(() {
                        _editEnabled = !_editEnabled;
                      });
                    }),
              ),
            ],
          ),
        ),
      )
    ]);
  }

  List<Widget> get _addOns {
    List<Widget> addOnsList = [];
    if (widget.isPrograms) {
      addOnsList.addAll([_privateLi, _publicLi]);
    } else if (widget.mainPageSort) {
      addOnsList.addAll([
        _nonUserCreatedFolderListItems(ProfileVideoStudyNonIdFolderFilter.all),
        _nonUserCreatedFolderListItems(
            ProfileVideoStudyNonIdFolderFilter.recentlyViewed),
      ]);
      if (profileBelongsToUser) {
        addOnsList.addAll([
          _nonUserCreatedFolderListItems(
              ProfileVideoStudyNonIdFolderFilter.unassigned),
          _nonUserCreatedFolderListItems(
              ProfileVideoStudyNonIdFolderFilter.private),
        ]);
      }
      addOnsList.add(
        _nonUserCreatedFolderListItems(
            ProfileVideoStudyNonIdFolderFilter.public),
      );
    } else {
      addOnsList.add(_folderInput);
    }
    return addOnsList;
  }

  void _onChanged() {
    if (widget.isPrograms) {
      widget.onProgramsChanged!(_isPublic, _isPrivate, _selectedProgramIds);
    } else {
      if (widget.videoStudy != null) {
        VideoStudy updatedVideo = widget.videoStudy!;
        updatedVideo.folderIds = _selectedFolderIds;
        widget.onFoldersChanged!(updatedVideo);
      }
    }
  }

  Widget get _privateLi => ProfileVideoUploadDropdownListItem(
        checked: _isPrivate,
        onCheckChanged: () {
          setState(() {
            if (!_isPrivate) {
              _selectedProgramIds = [];
              _isPublic = false;
            }
            _isPrivate = !_isPrivate;
          });
          _onChanged();
        },
        type: CheckboxType.circle,
        title: AppLanguage.private,
        height: _listItemHeight,
        border: Border.fromBorderSide(BorderSide.none),
        editEnabled: _editEnabled,
        onTitleChanged: (String updatedTitle) {},
      );

  Widget get _publicLi => ProfileVideoUploadDropdownListItem(
        checked: _isPublic,
        onCheckChanged: () {
          setState(() {
            if (!_isPublic) {
              _selectedProgramIds = [];
              _isPrivate = false;
            }
            _isPublic = !_isPublic;
          });
          _onChanged();
        },
        type: CheckboxType.circle,
        title: AppLanguage.public,
        height: _listItemHeight,
        border: Border(top: _borderSide),
        editEnabled: _editEnabled,
      );

  Widget get _folderInput => ProfileVideoNewFolderInput(
        onAddFolder: (String newName) {
          Folder newFolder = Folder(name: newName);
          setState(() {
            _listItems.add(newFolder);
            _controllers.add(TextEditingController(text: newName));
          });
          _databaseUpdateUserFolders();
        },
        height: _listItemHeight,
        mainPageSort: widget.mainPageSort,
        border: Border(top: _borderSide),
        existingFolders: widget.listItems as List<Folder>,
      );

  Widget _nonUserCreatedFolderListItems(
          ProfileVideoStudyNonIdFolderFilter filter) =>
      ProfileVideoUploadDropdownListItem(
        onCheckChanged: () {
          widget.onFilterFolderNonIdSelect!(filter);
          Navigator.pop(context);
        },
        title: nonIdFolderFilterName(filter,
                widget.profileVideoStudyType == ProfileVideoStudyType.video) ??
            "",
        mainPageSort: widget.mainPageSort,
        height: _listItemHeight,
        border: Border(top: _borderSide),
        editEnabled: _editEnabled,
        builtIn: true,
        disabled: filter == ProfileVideoStudyNonIdFolderFilter.recentlyViewed &&
            (widget.recentlyViewedVideoStudys == null ||
                widget.recentlyViewedVideoStudys!.isEmpty),
      );

  Widget _basicListItem(int index) {
    String id = _listItems[index].id!;
    return ProfileVideoUploadDropdownListItem(
      checked: (widget.isPrograms ? _selectedProgramIds : _selectedFolderIds)
          .contains(id),
      onCheckChanged: () {
        if (widget.onFilterFolderIdSelect != null) {
          widget.onFilterFolderIdSelect!(id);
          Navigator.pop(context);
        } else {
          setState(() {
            if (widget.isPrograms) {
              _isPrivate = false;
              _isPublic = false;
              if (!_selectedProgramIds.contains(id)) {
                _selectedProgramIds.add(id);
              } else {
                _selectedProgramIds.remove(id);
              }
            } else {
              if (!_selectedFolderIds.contains(id)) {
                _selectedFolderIds.add(id);
              } else {
                _selectedFolderIds.remove(id);
              }
            }
            _onChanged();
          });
        }
      },
      type: CheckboxType.square,
      title:
          widget.isPrograms ? _listItems[index].title : _listItems[index].name,
      mainPageSort: widget.mainPageSort,
      height: _listItemHeight,
      border: index - _addOns.length == _listItems.length
          ? Border(bottom: _borderSide)
          : Border(top: _borderSide),
      editEnabled: _editEnabled,
      folderId: _listItems[index].id,
      onDelete: (String folderId) {
        setState(() {
          _listItems.removeAt(index);
          _controllers.removeAt(index);
        });
      },
      controller: !widget.mainPageSort ? null : _controllers[index],
      onTitleChanged: (String updatedTitle) =>
          _listItems[index].name = updatedTitle,
    );
  }

  void _databaseUpdateUserFolders() => database.updateUserFolders(
        _listItems.map((folder) => (folder as Folder).toMap()).toList(),
        isVideo: widget.profileVideoStudyType == ProfileVideoStudyType.video);

  
  String? nonIdFolderFilterName(ProfileVideoStudyNonIdFolderFilter? filter, bool isVideo) {
    switch (filter) {
      case ProfileVideoStudyNonIdFolderFilter.all:
        return AppLanguage.all;
      case ProfileVideoStudyNonIdFolderFilter.recentlyViewed:
        return isVideo ? AppLanguage.recentlyViewed : AppLanguage.recentlyRead;
      case ProfileVideoStudyNonIdFolderFilter.unassigned:
        return AppLanguage.unassigned;
      case ProfileVideoStudyNonIdFolderFilter.public:
        return AppLanguage.public;
      case ProfileVideoStudyNonIdFolderFilter.private:
        return AppLanguage.private;
      default:
        return null;
    }
  }
}
