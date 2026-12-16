import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/widgets/options_menu.dart';
import 'package:mura/widgets/text_display.dart';

import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';
import 'widgets/draggable_motivators_list.dart';
import 'widgets/user_list_spu.dart';

enum SortFilter { atoZ, ztoA, recent }

class TabbedUserListDialog extends StatefulWidget {
  const TabbedUserListDialog({
    super.key,
    required this.title,
    required this.profileBelongsToUser,
    required this.userInfo,
  });

  final String title;
  final bool profileBelongsToUser;
  final UserInfo userInfo;

  @override
  State<TabbedUserListDialog> createState() => _TabbedUserListDialogState();
}

class _TabbedUserListDialogState extends State<TabbedUserListDialog> with SingleTickerProviderStateMixin {
  bool isDraggable = false;
  bool firstTabHasDeleteModeOn = false;
  bool secondTabHasDeleteModeOn = false;
  bool isMotivators = false;
  late Database database;
  late UserModel userModel;

  late final TabController _tabController;
  late final PaginationProvider firstTabPaginationService;
  late final PaginationProvider secondTabPaginationService;
  late final ValueNotifier<SortFilter?> _sortFilter;
  bool isFirstTabSelected = true;

  @override
  void initState() {
    database = Database(userId: widget.userInfo.userId);
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _sortFilter = ValueNotifier<SortFilter?>(null);
    isMotivators = widget.title == AppLanguage.motivators;
    firstTabPaginationService = PaginationService(
        query: isMotivators 
            ? database.getProfileMotivators()
            : database.getProfilebelievers(),
        itemsPerPage: 20);
    secondTabPaginationService = PaginationService(
        query: isMotivators 
            ? database.getProfileMotivating()
            : database.getProfilebelieving(),
        itemsPerPage: 20);
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _sortFilter.dispose();
    firstTabPaginationService.dispose();
    secondTabPaginationService.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    isMotivators = widget.title == AppLanguage.motivators;
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        TabBar(
          controller: _tabController,
          isScrollable: false,
          labelPadding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(
              width: 2.0,
              color: AppColors.white,
            ),
            insets: EdgeInsets.only(
              left: Dimensions.THIN_MARGIN,
              right: Dimensions.SLIM_MARGIN,
            ),
            borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
          ),
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.black,
          indicatorSize: TabBarIndicatorSize.label,
          indicatorColor: AppColors.transparent,
          dividerColor: AppColors.transparent,
          labelStyle: TextStyle(
            fontSize: FontSize.normal.fontSize,
            fontWeight: FontWeight.bold,
          ),
          tabs: [
            _tab(widget.title, showReorder: isMotivators, tabIndex: 1),
            _tab(isMotivators ? AppLanguage.motivating : AppLanguage.believing,
                tabIndex: 2),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [_userList(true), _userList(false)]),
        )
      ],
    );
  }

  _tab(title, {bool showReorder = false, required int tabIndex}) => Tab(
      child: Padding(
        padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            TextDisplay(
              text: title, 
              fontColor: _tabController.index == (tabIndex - 1) ? FontColor.white : FontColor.black,
            ),
            if (widget.profileBelongsToUser)
              OptionsMenu(
                customChild: Icon(
                  Icons.arrow_drop_down,
                  color: _tabController.index == (tabIndex - 1) ? AppColors.white : AppColors.black,
                ),
                listItems: _getListItems(tabIndex: tabIndex, showReorder: showReorder),
              )
        ]),
      ));

  Widget _userList(bool isFirstTab) {
    if (isFirstTab) {
      return PaginatianDataBuilder(
        paginationService: firstTabPaginationService,
        emptyListWidget: UserListSPU(usersList: List.generate(20, (index) => null), deleteModeOn: false),
        dataWidgetBuilder: (data, scrollController) {
          List<BelieverMotivator> userData = data.map((json) => BelieverMotivator.fromMap(json)).toList();
          return ValueListenableBuilder(
            valueListenable: _sortFilter,
            builder: (context, value, child) {
              _applySortingFilters(userData);
              if (isMotivators) {
                return DraggableMotivatorsList(
                    isMotivators: isMotivators,
                    dragDisabled: !isDraggable,
                    userList: userData);
              } else {
                List<BelieverMotivator?> motivatingList = userData;
                if (userData.length < 10) {
                  motivatingList = List.generate(20, (index) => (index < userData.length)
                  ? userData[index] : null);
                }
                return UserListSPU(
                    usersList: motivatingList,
                    controller: scrollController,
                    deleteModeOn: firstTabHasDeleteModeOn,
                    onDelete: (String userId) => _onDelete(userId, true));
              }
            });
        });
    } else {
      return PaginatianDataBuilder(
        paginationService: secondTabPaginationService,
        emptyListWidget: UserListSPU(usersList: List.generate(isMotivators ? 10 : 20, (index) => null), deleteModeOn: false),
        dataWidgetBuilder: (data, scrollController) {
          List<BelieverMotivator?> userData = data.map((json) => BelieverMotivator.fromMap(json)).toList();
          return ValueListenableBuilder(
            valueListenable: _sortFilter,
            builder: (context, __, _) {
              _applySortingFilters(userData);
              List<BelieverMotivator?> motivatingList = userData;
              if (userData.length < 10) {
                motivatingList = List.generate(isMotivators ? 10 : 20, (index) => (index < userData.length)
                  ? userData[index] : null);
              }
              return UserListSPU(
                usersList: motivatingList,
                controller: scrollController,
                deleteModeOn: secondTabHasDeleteModeOn,
                onDelete: (String userId) => _onDelete(userId, false),
              );
            });
        });
    }
  }

  _onDelete(String userId, bool isFirstTab) {
    if (isFirstTab) {
      if (isMotivators) return;
        // User is removing a believer
        AppDialog.yesNoDialog(
          context,
          message: AppLanguage.removingbelieverConfirm,
          onYesClick: () {
            _showMessage(AppLanguage.removeBeliever);
            widget.userInfo.removebeliever(userId);
            database.disbelieveUser(userIdToDisbelieve: userModel.userId, disbelievingUserId: userId);
            setState(() {});
          });
    } else {
      if (!isMotivators) return; 
        // User is removing a motivating
        AppDialog.yesNoDialog(
          context,
          message: AppLanguage.removingMotivatingConfirm,
          onYesClick: () {
            _showMessage(AppLanguage.removeMotivating);
            widget.userInfo.removeMotivating(userId);
            database.unmotivateUser(userIdToUnmotivate: userId, unMotivatingUserId: userModel.userId);
            setState(() {});
          });
    }
  }

  _showMessage(String message) => AppMethods.showToast(context, message: message);

  void _applySortingFilters(List<BelieverMotivator?> users) {
    switch (_sortFilter.value) {
      case SortFilter.atoZ:
        users.sort((a, b) => (a?.firstName.toLowerCase() ?? "").compareTo((b?.firstName.toLowerCase() ?? "")));
        break;
      case SortFilter.ztoA:
        users.sort((a, b) => (b?.firstName.toLowerCase() ?? "").compareTo((a?.firstName.toLowerCase() ?? "")));
        break;
      case SortFilter.recent:
        users.sort((a, b) => a?.believeTime != null && b?.believeTime != null
              ? b!.believeTime!.compareTo(a!.believeTime!)
              : -1);
        return;
      default:
        break;
    }
  }

  List<OptionsMenuItem> _getListItems({required int tabIndex, required bool showReorder}) {
    List<OptionsMenuItem> listItems = [];
    // Edit option is available for Motivating and believers
    if ((isMotivators && tabIndex == 2) || (!isMotivators && tabIndex == 1)) {
      listItems.add(OptionsMenuItem(
        text: TextDisplay(
            text: AppLanguage.edit,
            fontColor: FontColor.primary,
            fontSize: FontSize.large),
        icon: Icons.edit,
        onTap: () => setState(() {
          if (tabIndex == 1) {
            firstTabHasDeleteModeOn = !firstTabHasDeleteModeOn;
          } else {
            secondTabHasDeleteModeOn = !secondTabHasDeleteModeOn;
          }
          Navigator.pop(context);
        }),
        isLast: isMotivators
          ? showReorder ? false : true
          : false,
      ));
    }
    if (showReorder) {
      listItems.add(OptionsMenuItem(
        text: TextDisplay(
          text: AppLanguage.reorder,
          fontColor: FontColor.primary,
          fontSize: FontSize.large),
        onTap: () => setState(() {
          isDraggable = !isDraggable;
          Navigator.pop(context);
        }),
        isLast: isMotivators ? true : false,
      ));
    }
    if (!isMotivators) {
      listItems.addAll([
        OptionsMenuItem(
          text: TextDisplay(
              text: AppLanguage.aToZ,
              fontColor: FontColor.primary,
              fontSize: FontSize.large),
          onTap: () {
            _sortFilter.value = SortFilter.atoZ;
            Navigator.pop(context);
          },
          isLast: false,
        ),
        OptionsMenuItem(
          text: TextDisplay(
              text: AppLanguage.zToA,
              fontColor: FontColor.primary,
              fontSize: FontSize.large),
          onTap: () {
            _sortFilter.value = SortFilter.ztoA;
            Navigator.pop(context);
          },
          isLast: false,
        ),
        OptionsMenuItem(
          text: TextDisplay(
              text: AppLanguage.recent,
              fontColor: FontColor.primary,
              fontSize: FontSize.large),
          icon: Icons.access_time,
          onTap: () {
            _sortFilter.value = SortFilter.recent;
            Navigator.pop(context);
          },
          isLast: true,
        ),
      ]);
    }
    return listItems;
  }
}
