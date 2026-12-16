import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/utils/chat_types.dart';
import 'package:mura/widgets/date_time_chooser.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class SendLaterMessageChatBubble extends StatefulWidget {
  const SendLaterMessageChatBubble(
      {super.key,
      required this.message,
      required this.chatType,
      required this.controller,
      required this.chatId,
      required this.isNote,
      required this.isSelected});

  final SavedScheduledMessages message;
  final TextEditingController? controller;
  final ChatType? chatType;
  final String? chatId;
  final bool isNote;
  final bool isSelected;

  @override
  State<SendLaterMessageChatBubble> createState() => _SendLaterMessageChatBubbleState();
}

class _SendLaterMessageChatBubbleState extends State<SendLaterMessageChatBubble> {
  bool readOnly = true;
  late final TextEditingController _controller;
  int? maxLines = 10;

  @override
  void initState() {
    readOnly = !widget.isSelected;
    _controller = TextEditingController(text: widget.message.chatMessage.content);
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    bool isScheduled = widget.message.scheduledDate != null;
    final textPainter = TextPainter(
      text: TextSpan(
          text: widget.message.chatMessage.content,
          style: TextStyle(
            fontSize: FontSize.large.fontSize,
          )),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: _getBubbleWidth);
    return Padding(
      padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!widget.isNote)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(Dimensions.SMALL_CARD_ROUNDING),
                    ),
                  ),
                  width: 40,
                  padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                  alignment: Alignment.centerLeft,
                  child: TappableIcon(
                    Icons.send,
                    color: AppColors.black,
                    size: Dimensions.MEDIUM_SMALL_ICON_SIZE,
                    onTap: () {
                      if (!widget.isNote) {
                        String messageId = widget.message.id;
                        database.deleteUsersSavedMessage(messageId);
                        Navigator.of(context).pop();
                        widget.controller?.text = widget.message.chatMessage.content;
                        AppMethods.showToast(context, message: AppLanguage.chatMessageUnsaved);
                      } else {
                        AppMethods.showToast(context, message: AppLanguage.cannotSendinNote);
                      }
                    },
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: (isScheduled) ? AppColors.white : null,
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(Dimensions.SMALL_CARD_ROUNDING),
                    ),
                  ),
                  width: 40,
                  padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                  margin: EdgeInsets.only(top: Dimensions.THIN_MARGIN),
                  alignment: Alignment.centerLeft,
                  child: DateTimeChooser(
                    icon: isScheduled ? Icons.history_toggle_off : null,
                    size: Dimensions.MEDIUM_SMALL_ICON_SIZE,
                    color: (isScheduled) ? AppColors.black : AppColors.white,
                    onIconTap: () => AppDialog.messageDialog(context, message: AppLanguage.saveMessageDelayMessage),
                    onSelected: (dateTime) async {
                      if (dateTime.hasPassed) return;

                      setState(() {
                        widget.message.chatId = widget.chatId;
                        widget.message.scheduledDate = dateTime;
                        widget.message.savedOrScheduledIn = widget.chatType;
                      });
                      database.updateUsersSavedMessages(widget.message.toMap(), widget.message.id);
                    }),
                ),
              ],
            ),
          Expanded(
            child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(
                      bottomLeft:
                          (isScheduled) ? Radius.zero : Radius.circular(Dimensions.CARD_ROUNDING),
                      topRight: Radius.circular(Dimensions.CARD_ROUNDING),
                      bottomRight: Radius.circular(Dimensions.CARD_ROUNDING)),
                ),
                padding: EdgeInsets.symmetric(horizontal: Dimensions.THIN_MARGIN),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: TextDisplay(
                        text: _chatTimeLabel(_getChatName),
                        fontSize: FontSize.smaller,
                        fontColor: FontColor.primary,
                      ),
                    ),
                    (readOnly)
                        ? InkWell(
                            onTap: () => setState(() {
                              readOnly = false;
                              _controller.text = widget.message.chatMessage.content;
                            }),
                            child: Container(
                              constraints: BoxConstraints(minHeight: 52),
                              alignment: Alignment.centerLeft,
                              child: RichText(
                                maxLines: maxLines,
                                text: TextSpan(
                                  text: widget.message.chatMessage.content,
                                  style: TextStyle(
                                    color: FontColor.black.color,
                                    fontSize: FontSize.large.fontSize,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : TextField(
                      controller: _controller,
                      autofocus: true,
                      decoration: InputDecoration(
                          border: InputBorder.none, contentPadding: EdgeInsets.zero),
                      style: TextStyle(
                        color: FontColor.black.color,
                        fontSize: FontSize.large.fontSize,
                      ),
                      keyboardType: TextInputType.text,
                      minLines: 1,
                      maxLines: maxLines,
                      readOnly: readOnly,
                      onTap: () => setState(() => readOnly = false),
                      onTapOutside: (event) => setState(() => readOnly = true),
                      onEditingComplete: () {
                        if (_controller.text.isBlank) {
                          String messageId = widget.message.id;
                          database.deleteUsersSavedMessage(messageId);
                          AppMethods.showToast(context, message: AppLanguage.chatMessageDeleted);
                        } else if (_controller.text != widget.message.chatMessage.content) {
                          widget.message.chatMessage.content = _controller.text;
                          database.updateUsersSavedMessages(widget.message.toMap(), widget.message.id);
                          AppMethods.showToast(context, message: AppLanguage.chatUpdated);
                        }
                        setState(() => readOnly = true);
                      },
                    ),
                    if (textPainter.didExceedMaxLines)
                      Align(
                        alignment: Alignment.bottomRight,
                        child: TappableText(
                          text: AppLanguage.ellipseMore,
                          fontColor: FontColor.primary,
                          fontWeight: FontWeight.bold,
                          onTap: () => setState(() => maxLines = null),
                        ),
                      ),
                  ],
                )),
          ),
        ],
      ),
    );
  }

  String get _getChatName {
    switch (widget.message.savedOrScheduledIn) {
      case ChatType.private:
        return AppLanguage.pchat;
      case ChatType.program:
        return AppLanguage.program;
      case ChatType.sesh:
        return AppLanguage.sesh;
      default:
        return "";
    }
  }

  double get _getBubbleWidth {
    final screenWidth = MediaQuery.of(context).size.width;
    final bubbleWidth = screenWidth - Dimensions.SLIM_MARGIN - Dimensions.XXXLARGE_MARGIN;
    return bubbleWidth;
  }

  String _chatTimeLabel(String chatName) => (widget.message.scheduledDate != null)
      ? 'scheduled in $chatName for ${widget.message.scheduledDate?.fullDateTimeDescription}'
      : 'saved${widget.isNote || chatName.isEmpty ? "" : " in $chatName"} on ${widget.message.chatMessage.datetime.fullDateDescription}';
}
