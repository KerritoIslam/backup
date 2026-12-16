import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/pad_notes.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class PadNoteCard extends StatefulWidget {
  const PadNoteCard(
      {super.key,
      required this.note,
      required this.padNote,
      required this.isPageLined,
      required this.database,
      required this.listMode,
      this.isEmpty = false,
      required this.index,
      required this.onFocus});

  final PadNote padNote;
  final NoteContent note;
  final bool isPageLined;
  final bool? listMode;
  final bool isEmpty;
  final int index;
  final Database database;
  final Function(FocusNode node, int index) onFocus;

  @override
  State<PadNoteCard> createState() => _PadNoteCardState();
}

class _PadNoteCardState extends State<PadNoteCard> {
  late final FocusNode _focus;

  @override
  void initState() {
    _focus = FocusNode();
    _focus.addListener(() {
      widget.onFocus(_focus, widget.index);
      setState(() {});
    });
    super.initState();
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    InputBorder underlineInputBorder = OutlineInputBorder(
      gapPadding: 0.0,
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.zero
    );
    return Container(
      padding: EdgeInsets.only(left: Dimensions.THIN_MARGIN, bottom: Dimensions.THIN_MARGIN),
      height: Dimensions.PAD_NOTE_INPUT_HEIGHT,
      color: AppColors.offWhite,
      child: Row(
        children: [
          // Listing: list Row Number or Icon
          SizedBox(
            width: Dimensions.XLARGE_MARGIN,
            child: Opacity(
              opacity: !_focus.hasFocus ? AppConstants.disabledOpacity : 1,
              child: TextDisplay(
                  text: _getNoteListing,
                  fontColor: _focus.hasFocus ? FontColor.black : FontColor.feint,
                  fontWeight: FontWeight.w600,
                  fontSize: _getFontSize),
            ),
          ),
          // Main Content For Note Typing
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Note Edit And Update TextField in The NoatPad
                if (!widget.isEmpty)
                  Expanded(
                    child: TextFormField(
                      minLines: 1,
                      maxLines: 1,
                      focusNode: _focus,
                      initialValue: widget.note.text,
                      textAlignVertical: TextAlignVertical.top,
                      style: TextStyle(fontSize: Dimensions.XLARGE_FONT, fontWeight: FontWeight.normal),
                      scrollPadding: EdgeInsets.zero,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.zero,
                        border: underlineInputBorder,
                        focusedBorder: underlineInputBorder,
                        disabledBorder: underlineInputBorder,
                        errorBorder: underlineInputBorder,
                        focusedErrorBorder: underlineInputBorder,
                        enabledBorder: underlineInputBorder,
                      ),
                      onChanged: (value) {
                        if (value.isEmpty && widget.note != widget.padNote.notes.last) {
                          widget.padNote.removeNote(widget.note);
                          widget.database.updatePadNotes(
                              padId: widget.padNote.noteId,
                              padMap: widget.padNote.notesToMap());
                        } else if (value.isNotEmpty && value != widget.note.text) {
                          widget.note.text = value;
                          widget.padNote.updateDate = DateTime.now();
                          widget.database.updatePadNotes(
                              padId: widget.padNote.noteId,
                              padMap: widget.padNote.notesToMap());
                        }
                        if (value.isNotEmpty) {
                          TextPainter layoutPainter = TextPainter(
                            text: TextSpan(text: "$value}",
                            style: TextStyle(fontSize: Dimensions.XLARGE_FONT, fontWeight: FontWeight.w600)),
                            maxLines: 1,
                            textDirection: TextDirection.ltr)
                            ..layout(maxWidth: MediaQuery.sizeOf(context).width - (Dimensions.XLARGE_MARGIN * 3.5));
                          if (layoutPainter.didExceedMaxLines) {
                            _focus.nextFocus();
                          }
                          layoutPainter.dispose();
                        } else {
                          _focus.previousFocus();
                        }
                      },
                    ),
                  ),

                // Empty Note Underline NotePad
                Container(
                  height: Dimensions.THIN_MARGIN,
                  color: widget.isPageLined ? AppColors.white : AppColors.offWhite,
                ),
              ],
            ),
          ),

          // Star Icon Widget
          Opacity(
            opacity: !widget.note.isStarred && !_focus.hasFocus ? AppConstants.disabledOpacity : 1,
            child: TappableContainer(
              onTap: () {
                if (widget.isEmpty || widget.padNote.notes.last == widget.note) return;
                setState(() {
                  widget.note.isStarred = !widget.note.isStarred;
                  widget.padNote.updateDate = DateTime.now();
                  widget.database.updatePadNotes(
                      padId: widget.padNote.noteId,
                      padMap: widget.padNote.notesToMap());
                });
              },
              width: Dimensions.XLARGE_MARGIN,
              margin: EdgeInsets.only(left: Dimensions.THIN_MARGIN),
              child: Icon(
                widget.note.isStarred ? Icons.star : Icons.star_border,
                size: Dimensions.XSMALL_ICON_SIZE_PLUS,
                color: widget.note.isStarred
                  ? AppColors.secondaryAccent
                  : _focus.hasFocus ? AppColors.black : Colors.grey)),
          )
        ],
      ),
    );
  }

  String get _getNoteListing {
    int index = widget.index;
    switch (widget.listMode) {
      case true:
        return "${(index % 999) + 1}";
      case false:
        String columnName = "${(index % 99) + 1}";
        index = index ~/ 99;
        int remainder = index % 26;
        columnName = String.fromCharCode(remainder + 65) + columnName;
        return columnName;
      default:
        index = index % 702;
        String columnName = '';
        if (index >= 26) {
          int remainder = index % 26;
          columnName = String.fromCharCode(remainder + 97) + columnName;
          index = (index ~/ 26) - 1;
          remainder = index % 26;
          columnName = String.fromCharCode(remainder + 65) + columnName;
        } else {
          int remainder = index % 26;
          columnName = String.fromCharCode(remainder + 65);
        }
        return columnName;
    }
  }

  FontSize get _getFontSize {
    switch (_getNoteListing.length) {
      case 1:
        return FontSize.normalPlus;
      case 2:
        return FontSize.normal;
      case 3:
        return FontSize.smaller;
      default:
        return FontSize.normalPlus;
    }
  }
}
