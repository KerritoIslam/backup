import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/pad_notes.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/pad_tab_content/widget/pad_card.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/saved_message_list.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'bottom_pad_icon_trey.dart';

class PadNotesScreen extends StatefulWidget {
  const PadNotesScreen({super.key, required this.padNote});

  final PadNote padNote;

  @override
  State<PadNotesScreen> createState() => _PadNotesScreenState();
}

class _PadNotesScreenState extends State<PadNotesScreen> {
  late Database database;
  late UserModel userModel;
  bool? _listMode;
  bool _isPageLined = true;
  bool _isSure = false;
  bool _canEditTitle = false;
  int currentFocusIndex = 0; 
  late final ValueNotifier<bool> _hasFocus;
  FocusNode? _focus;
  late final ItemPositionsListener _itemPositionsListener;
  late final ItemScrollController _itemScrollController;

  @override
  void initState() {
    _itemScrollController = ItemScrollController();
    _itemPositionsListener = ItemPositionsListener.create();
    _hasFocus = ValueNotifier<bool>(false);
    super.initState();
  }

  @override
  void dispose() {
    _hasFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return BasePage(
      hasAppBar: false,
      child: Stack(
        children: [
          // Back Groung White Card
          _backgroundWhiteCard,

          // Main Notes Row Builder
          DatabaseWidget(
            databaseCall: database.getPadNoteStream(widget.padNote.noteId),
            assignId: true,
            showLoading: false,
            pageGenerator: (rawData) {
              PadNote padNote =
                  rawData.isEmpty ? widget.padNote : PadNote.fromMap(rawData);
              widget.padNote.notes = padNote.notes;
              widget.padNote.updateDate = padNote.updateDate;
              return ScrollablePositionedList.builder(
                itemPositionsListener: _itemPositionsListener,
                itemScrollController: _itemScrollController,
                padding: EdgeInsets.zero,
                itemCount: padNote.notes.length + 2,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Column(
                      children: [
                        // Top Appbar Margin
                        SizedBox(height: Dimensions.APPBAR_BAR_HEIGHT),
                        // Update Time Widget
                        _updateDate(padNote),
                      ],
                    );
                  } else if (index == widget.padNote.notes.length + 1) {
                    return Column(
                      children: [
                        // Fill the remaning Note Book
                        ..._getRemaningLinePage(padNote),

                        // Bottom Icon Trey Widget margin
                        Container(height: Dimensions.LIST_TILE_HEIGHT),
                      ],
                    );
                  }
                  // Notes view Row Widget
                  return PadNoteCard(
                    note: padNote.notes.elementAt(index - 1),
                    listMode: _listMode,
                    padNote: padNote,
                    index: index - 1,
                    isPageLined: _isPageLined,
                    onFocus: (node, index) {
                      _focus = node;
                      currentFocusIndex = index;
                      _hasFocus.value = node.hasFocus;
                    },
                    database: database);
                },
              );
            },
            downloadMethod: DownloadMethod.stream),
          
          // return Icon
          Positioned(
            bottom: Dimensions.BOTTOM_BAR_HEIGHT,
            right: Dimensions.XXLARGE_MARGIN,
            child: InkWell(
              onTap: () {
                if (currentFocusIndex >= widget.padNote.notes.length - 2) {
                  widget.padNote.addNote(NoteContent(text: ""));
                  database.updatePadNotes(padId: widget.padNote.noteId, padMap: widget.padNote.notesToMap());
                  _itemScrollController.scrollTo(index: currentFocusIndex, duration: AppConstants.animationDuration, alignment: 0.6);
                }
                _focus?.nextFocus();
              },
              child: ValueListenableBuilder<bool>(
                valueListenable: _hasFocus,
                builder: (context, hasFocus, _) {
                  if (hasFocus) {
                    return Icon(
                      Icons.keyboard_return,
                      size: Dimensions.NORMAL_ICON_SIZE);
                  }
                  return SizedBox.shrink();
                }), 
              
            )),
          // top Star Scroll Arrow
          Positioned(
            top: Dimensions.APPBAR_BAR_HEIGHT - Dimensions.SLIM_MARGIN,
            right: -5,
            child: ValueListenableBuilder<Iterable<ItemPosition>>(
              valueListenable: _itemPositionsListener.itemPositions,
              builder: (context, value, child) {
                if (value.isNotEmpty) {
                  int firstIndex = value.reduce((value, element) => value.index > element.index ? element : value).index;
                  if (firstIndex > 1) {
                    Iterable<NoteContent> starredAbove = widget.padNote.notes.sublist(0, firstIndex).where((element) => element.isStarred);
                    if (starredAbove.isNotEmpty) {
                      return InkWell(
                        onTap: () => _itemScrollController.scrollTo(
                              index: widget.padNote.notes.indexOf(starredAbove.last),
                              duration: Durations.long2),
                        child: child,
                      );
                    }
                  }

                }
                return SizedBox.shrink();
              },
              child: Icon(
                Icons.keyboard_arrow_up_sharp,
                size: Dimensions.NORMAL_ICON_SIZE))
            ),
          // bottom star scroll arrow
          Positioned(
            bottom: Dimensions.LIST_TILE_HEIGHT - Dimensions.SLIM_NORMAL_MARGIN,
            right: -5,
            child: ValueListenableBuilder<Iterable<ItemPosition>>(
              valueListenable: _itemPositionsListener.itemPositions,
              builder: (context, value, child) {
                if (value.isNotEmpty) {
                  int lastIndex = value.reduce((value, element) => value.index < element.index ? element : value).index;
                  if (value.isNotEmpty && lastIndex < widget.padNote.notes.length) {
                    Iterable<NoteContent> starredbelow = widget.padNote.notes.sublist(lastIndex).where((element) => element.isStarred);
                    if (starredbelow.isNotEmpty) {
                      return InkWell(
                        onTap: () => _itemScrollController.scrollTo(
                            index: widget.padNote.notes.indexOf(starredbelow.first),
                            duration: Durations.long2),
                        child: child,
                      );
                    }
                  }
                }
                return SizedBox.shrink();
              },
              child: Icon(
                Icons.keyboard_arrow_down_sharp,
                size: Dimensions.NORMAL_ICON_SIZE))
          ),
          // Notes Title Appbar
          Positioned(top: 0, left: 0, right: 0, child: _noteTitle),
          // Notes Icon Bottom Trey
          Positioned(bottom: 0, left: 0, right: 0, child: _bottomIconTrey),
        ],
      ),
    );
  }

  Widget get _backgroundWhiteCard => Column(
      children: [
        // Top Appbar Margin
        SizedBox(height: Dimensions.APPBAR_BAR_HEIGHT),

        // White background Container
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              border: Border.symmetric(horizontal: BorderSide(color: AppColors.black, width: 1.5)),
            ),
          ),
        ),

        // Bottom Icon Trey Margin
        Container(height: Dimensions.LIST_TILE_HEIGHT),
      ],
    );

  BottomPadIconTrey get _bottomIconTrey => BottomPadIconTrey(
      onTapUnderline: () => setState(() {
        _isPageLined = !_isPageLined;
      }),
      onTapListing: () => setState(() {
        if (_listMode == null) {
          _listMode = true;
        } else if (_listMode == true) {
          _listMode = false;
        } else {
          _listMode = null;
        }
      }),
      onTapDelete: () {
        if (_isSure) {
          database.deletePadeNote(widget.padNote.noteId);
          Navigator.pop(context);
          AppMethods.showToast(context, message: AppLanguage.noteDeleted);
        } else {
          setState(() {
            _isSure = true;
          });
          Future.delayed(AppConstants.longSureAction, (() {
            if (mounted) {
              setState(() {
                _isSure = false;
              });
            }
          }));
        }
      },
      onTapLock: () {
        if (widget.padNote.isLocked) {
          setState(() {
            widget.padNote.isLocked = false;
            database.updatePadLock(
              padId: widget.padNote.noteId,
              isLocked: false);
          });
        } else {
          AppPreferences.getPin()
            .then((userPin) => InfoSeriesPopup.showPinLoginPopUp(context,
              widget.padNote.userId, userPin ?? "",
              onPop: () {},
              onPinSucess: () {
                setState(() {
                  widget.padNote.isLocked = true;
                  database.updatePadLock(padId: widget.padNote.noteId, isLocked: true);
                });
              }));
        }
      },
      onTapSendLater: () {
        String noteText = widget.padNote.notesListToString();
        if (noteText.isEmpty) return;
        if (widget.padNote.hasUpdatedSinceLastSave()) {
          
          SavedScheduledMessages message = SavedScheduledMessages(
            author: userModel.userId,
            chatMessage: ChatMessage(
                  author: userModel.userId,
                  content: noteText,
                  datetime: DateTime.now(),
                  name: "${userModel.firstName} ${userModel.lastName}"));

          database.uploadUsersNewSavedMessage(message.toMap(),
            onDone: (messageId) {
              widget.padNote.lastsavedMessageId = messageId;
            });
          database.updatePadlastSaved(padId: widget.padNote.noteId);
          widget.padNote.lastSavedDate = DateTime.now();
          _showSavedMessageList(null);
          AppMethods.showToast(context, message: AppLanguage.chatMessageSaved);
        } else {
          _showSavedMessageList(widget.padNote.lastsavedMessageId);
          AppMethods.showToast(context, message: AppLanguage.alreadySavedthisNote);
        }
      },
      isPageLined: _isPageLined,
      isSure: _isSure,
      isLocked: widget.padNote.isLocked);

  Widget _updateDate(PadNote padNote) => Padding(
    padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
    child: TextDisplay(
        text: (padNote.updateDate ?? DateTime.now()).chatFormatted,
        textAlign: TextAlign.center,
        fontSize: FontSize.smaller),
  );

  Widget get _noteTitle => GlassContainer(
        height: Dimensions.APPBAR_BAR_HEIGHT,
        noGradient: true,
        rounding: BorderRadius.zero,
        child: Stack(
          alignment: AlignmentDirectional.center,
          children: [
            // Notes Title Widget
            Container(
              width: MediaQuery.sizeOf(context).width - Dimensions.LARGE_ICON_SIZE - Dimensions.NORMAL_ICON_SIZE,
              alignment: Alignment.bottomCenter,
              child: StatefulBuilder(
                builder: (context, setState) => TextFormField(
                  minLines: 1,
                  maxLines: 2,
                  maxLength: 50,
                  canRequestFocus: _canEditTitle,
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                  textAlign: TextAlign.center,
                  initialValue: widget.padNote.title,
                  decoration: InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                  style: TextStyle(
                    fontSize: FontSize.xlargeplus.fontSize,
                    fontWeight: FontWeight.bold
                  ),
                  onTap: () => setState(() {
                    _canEditTitle = true;
                  }),
                  onTapOutside: (event) => setState(() {
                    _canEditTitle = false;
                  }),
                  onChanged: (value) {
                    if (value.isNotEmpty && value != widget.padNote.title) {
                      widget.padNote.title = value;
                      database.updatePadTitle(padId: widget.padNote.noteId, title: value);
                    }
                  },
                )
              ),
            ),
            // Back Icon Button
            Positioned(
              left: 0,
              bottom: 0,
              child: TappableContainer(
                width: Dimensions.NORMAL_ICON_SIZE,
                height: Dimensions.LARGE_ICON_SIZE,
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.arrow_back_rounded,
                    color: AppColors.appbarIcons, size: Dimensions.NORMAL_ICON_SIZE),
              ),
            ),
          ],
        ),
      );

  List<Widget> _getRemaningLinePage(PadNote padNote) {
    double height = MediaQuery.sizeOf(context).height;
    double notePadHeight = height - Dimensions.APPBAR_BAR_HEIGHT - Dimensions.LIST_TILE_HEIGHT - Dimensions.SLIM_MARGIN;
    int numberOfLines = notePadHeight ~/ Dimensions.PAD_NOTE_INPUT_HEIGHT;
    int notesLength = padNote.notes.length;
    int dummyLines = max(5, numberOfLines - notesLength);
    return List.generate(dummyLines,
      (index) => PadNoteCard(
        note: padNote.notes.last,
        padNote: padNote,
        isPageLined: _isPageLined,
        database: database,
        isEmpty: true,
        onFocus: (node, index) => _focus = node,
        index: notesLength + index,
        listMode: _listMode));
  }

  void _showSavedMessageList(String? selectedMessageId) => SlidingPopUp.slidingPopUpBottom(context,
      child: Expanded(
          child: SavedMessageList(isNote: true, selectedMessageId: selectedMessageId)),
      height: SlidingPopUpHeight.almostFull,
      title: AppLanguage.sendLater);

}
