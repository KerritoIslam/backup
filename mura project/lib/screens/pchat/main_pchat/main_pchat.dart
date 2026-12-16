import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/filter_tag.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/text_display.dart';
import '../../../objects/user_info.dart';
import 'widgets/animated_search_bar.dart';
import 'package:mura/screens/pchat/widgets/pchat_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/*
create chat rooms firestore with auto generated id in each user firestore. Address will be userid-chatId, whoever starts the chat gets it
  header
    chat title - empty string, if empty use uid that isn't your to find user
    avatar
    last message - keep updating with the latest message in the chat
      author - userid of author
      content - of last message
      datetime - utc date time of last message
  participants - list of uid
  messages - list of messages
    datetime, content, author

create pchat firestore with uid as id
  contains list of chat rooms
    room id
    last opened - keep updating last time the chat room was opened by the user

 */

class MainPchat extends StatefulWidget {
  const MainPchat({super.key, required this.userId});

  final String userId;
  @override
  State<MainPchat> createState() => _MainPchatState();
}

class _MainPchatState extends State<MainPchat> {
  final Completer<void> _viewBuiltCompleter = Completer<void>();

  late Database database;
  bool viewHasLoaded = false;
  bool pchatPopUp = false;
  bool pchatCheck = false;
  bool databaseDownloadCheck = false;
  late UserInfo currentUserInfo;
  late final ScrollController _scrollController;
  late final TextEditingController _controller;
  late final PaginationService _chatsPagination;

  late final ValueNotifier<ChatFilter?> _selectedFilters;
  late final ValueNotifier<String> _textFilter;

  @override
  void initState() {
    database = Database(userId: widget.userId);
    _controller = TextEditingController()..addListener(() { 
      _textFilter.value = _controller.text;
    });
    _textFilter = ValueNotifier<String>(_controller.text);
    _scrollController = ScrollController();
    _selectedFilters = ValueNotifier<ChatFilter?>(null);
    _chatsPagination = PaginationService(
        query: database.getCurrentUserPchatQuery(null), itemsPerPage: 15);
    currentUserInfo = UserInfo();
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _viewBuiltCompleter.complete());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controller.dispose();
    _selectedFilters.dispose();
    _chatsPagination.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    _viewBuiltCompleter.future.then((_) async {
      if (!viewHasLoaded) {
        viewHasLoaded = true;
        await Future.delayed(Duration(seconds: 2));

        if (!databaseDownloadCheck) {
          currentUserInfo = UserInfo();

          databaseDownloadCheck = true;
          var snapshot = await database.downloadUserInfo(userId: widget.userId);
          currentUserInfo = UserInfo.fromSnapshot(snapshot);
          Future.delayed(Duration(seconds: 0), () {
            pchatCheck = currentUserInfo.infoSeries?.pchat ?? false;
            if (pchatCheck == false && pchatPopUp == false) {
              pchatPopUp = true;
              InfoSeriesPopup.showPchatPopUp(
                  context, currentUserInfo, database);
            }
          });
        }
      }
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      title: AppLanguage.pchat,
      padding: EdgeInsets.only(
          top: 0, left: Dimensions.THIN_MARGIN, right: Dimensions.THIN_MARGIN),
      secondAction: SecondAction.none,
      rightAction: RightAction.notifications,
      leftAction: LeftAction.back,
      onAppbarTap: () => _scrollController.animateTo(0,
          duration: const Duration(milliseconds: 300), curve: Curves.easeIn),
      child: Column(
        children: [
          AnimatedSearchBar(
              scrollController: _scrollController, controller: _controller),
          SizedBox(height: Dimensions.SLIM_NORMAL_MARGIN),
          _filterOptionRow(),
          Expanded(
            child: InfiniteScrollListView<Map<String, dynamic>>(
              paginationService: _chatsPagination,
              scrollController: _scrollController,
              assignId: true,
              sortFilterData: (dataList) {
                final unreadlist = dataList.where((e) => e[AppConstants.hasUnreadMessages]).toList();
                final readList = dataList.where((e) => !e[AppConstants.hasUnreadMessages]).toList();

                unreadlist.sort((a, b) {
                  final aLastmessage = a[AppConstants.lastMessage];
                  final bLastmessage = b[AppConstants.lastMessage];
                  DateTime aDate = aLastmessage?[AppConstants.utcDateTime]?.toDate() ?? aLastmessage?[AppConstants.updateUtcDateTime]?.toDate() ?? DateTime.now();
                  DateTime bDate = bLastmessage?[AppConstants.utcDateTime]?.toDate() ?? bLastmessage?[AppConstants.updateUtcDateTime]?.toDate() ?? DateTime.now();
                  return bDate.compareTo(aDate);
                });
                readList.sort((a, b) {
                  final aLastmessage = a[AppConstants.lastMessage];
                  final bLastmessage = b[AppConstants.lastMessage];
                  DateTime aDate = aLastmessage?[AppConstants.utcDateTime]?.toDate() ?? aLastmessage?[AppConstants.updateUtcDateTime]?.toDate() ?? DateTime.now();
                  DateTime bDate = bLastmessage?[AppConstants.utcDateTime]?.toDate() ?? bLastmessage?[AppConstants.updateUtcDateTime]?.toDate() ?? DateTime.now();
                  return bDate.compareTo(aDate);
                });
                
                return [...unreadlist, ...readList];
              },
              itemBuilder: (chatInfo, index, _) => Padding(
                  padding: EdgeInsets.symmetric(vertical: Dimensions.THIN_MARGIN),
                  child: ValueListenableBuilder<String>(
                    valueListenable: _textFilter,
                    builder: (context, value, child) => PchatCard(
                        chatInfo: ParticipantInfo.fromMap(chatInfo),
                        currentUser: widget.userId,
                        database: database,
                        filterText: value.toLowerCase(),
                      ),
                  ),
                ),
            )
          )
        ],
      ),
    );
  }

  Widget _filterOptionRow() => SizedBox(
      width: MediaQuery.of(context).size.width,
      height: Dimensions.TABBAR_HEIGHT,
      child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
          child: Row(
            children: ChatFilter.values
                .map((filter) => DatabaseWidget(
                    databaseCall: database
                        .getCurrentUserPchatQuery((collection) =>
                            _filterChatsQuery(collection, filter))
                        .snapshots(),
                    isDownloadingCollection: true,
                    showLoading: false,
                    pageGenerator: (rawData) {
                      List<Map<String, dynamic>> chatData =
                          rawData[AppConstants.content] ?? [];
                      Iterable<ParticipantInfo> chatList = chatData
                          .map((chatinfo) => ParticipantInfo.fromMap(chatinfo));
                      return ValueListenableBuilder(
                          valueListenable: _selectedFilters,
                          builder: (context, __, _) => FilterTag(
                              title: _getTitleByFilter(filter),
                              badge: _getBedgeWidgetByFilter(filter, chatList),
                              selected: _getSelectedByFilter(filter),
                              hasNewContent: _hasNewContent(filter, chatList),
                              onTap: () => _filterOnTap(filter)));
                    },
                    downloadMethod: DownloadMethod.stream))
                .toList(),
          )));

  bool _hasNewContent(ChatFilter filter, Iterable<ParticipantInfo> chats) =>
      filter != ChatFilter.starred &&
      chats.any((chat) => chat.hasUnreadMesssages);

  Query _filterChatsQuery(Query collection, ChatFilter? filter) {
    switch (filter) {
      case ChatFilter.starred:
        return collection.where(AppConstants.isStarred, isEqualTo: true);
      case ChatFilter.inquery:
        return collection.where(AppConstants.filterTag,
            isEqualTo: ChatFilter.inquery.toString());
      case ChatFilter.believer:
        return collection.where(AppConstants.filterTag,
            isEqualTo: ChatFilter.believer.toString());
      case ChatFilter.client:
        return collection.where(AppConstants.filterTag,
            isEqualTo: ChatFilter.client.toString());
      case ChatFilter.business:
        return collection.where(AppConstants.filterTag,
            isEqualTo: ChatFilter.business.toString());
      default:
        return collection;
    }
  }

  String _getTitleByFilter(ChatFilter filter) {
    switch (filter) {
      case ChatFilter.starred:
        return AppLanguage.starred;
      case ChatFilter.inquery:
        return AppLanguage.inquery;
      case ChatFilter.believer:
        return AppLanguage.believer;
      case ChatFilter.client:
        return AppLanguage.client;
      case ChatFilter.business:
        return AppLanguage.business;
    }
  }

  Widget _getBedgeWidgetByFilter(
      ChatFilter filter, Iterable<ParticipantInfo> chats) {
    switch (filter) {
      case ChatFilter.starred:
        bool isStarSelected = _getSelectedByFilter(ChatFilter.starred);
        return Icon(Icons.star_rounded,
            color:
                (isStarSelected) ? AppColors.secondaryAccent : AppColors.white);
      default:
        String filterCount = "0";
        Iterable<ParticipantInfo> unreadChats =
            chats.where((chat) => chat.hasUnreadMesssages);
        if (unreadChats.isNotEmpty) {
          filterCount = unreadChats.length.toString();
        } else {
          filterCount = chats.length.toString();
        }

        return TextDisplay(
          text: filterCount,
          fontColor: FontColor.white,
          fontSize: FontSize.mainTabTitle,
          fontWeight: FontWeight.bold,
        );
    }
  }

  bool _getSelectedByFilter(ChatFilter filter) =>
      _selectedFilters.value == filter;

  void _filterOnTap(ChatFilter filter) {
    if (_getSelectedByFilter(filter)) {
      _selectedFilters.value = null;
    } else {
      _selectedFilters.value = filter;
    }
    _chatsPagination.didChangeDependencies(database.getCurrentUserPchatQuery(
        (collection) => _filterChatsQuery(collection, _selectedFilters.value)));
  }
}
