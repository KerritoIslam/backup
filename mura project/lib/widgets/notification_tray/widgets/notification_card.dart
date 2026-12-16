import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/notification/enums/notification_action.dart';
import 'package:mura/objects/notification/enums/notification_type.dart';
import 'package:mura/objects/notification/notification.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/show_more_text_by_line.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class NotificationCard extends StatefulWidget {
  const NotificationCard({super.key, required this.notification});

  final MuraNotification notification;

  @override
  State<NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<NotificationCard> {
  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);

    // confirm notification resolve after 6 hrs
    if (widget.notification.type == NotificationType.confirm &&
        !widget.notification.isResolved &&
        widget.notification.timestamp.add(Duration(hours: 6)).hasPassed) {
      widget.notification.isResolved = true;
      database.updateUserNotification(widget.notification.toMap());
    }
    // read notification if not read yet
    if (!widget.notification.alreadyRead) {
      Future.delayed(Duration(milliseconds: 1500)).then((value) {
        MuraNotification updatedNotification =
            MuraNotification.fromMap(widget.notification.toMap());
        updatedNotification.alreadyRead = true;
        return database.updateUserNotification(updatedNotification.toMap());
      });
    }
    return TappableContainer(
        color: !widget.notification.alreadyRead
            ? AppColors.offWhite
            : AppColors.transparent,
        onTap: () {
          MuraNotification updatedNotification =
              MuraNotification.fromMap(widget.notification.toMap());
          updatedNotification.alreadyRead = true;
          database.updateUserNotification(updatedNotification.toMap());
          widget.notification.runNotificationAction(
              context, widget.notification.onClickAction);
        },
        child: _cardContent(context));
  }

  String get _getFullText {
    String body = widget.notification.body ?? "";
    if (widget.notification.type == NotificationType.confirm &&
        widget.notification.isResolved) {
      String confirmPhrase = '${AppLanguage.confirmed}:';
      widget.notification.boldedPhrases =
          widget.notification.boldedPhrases == null
              ? [confirmPhrase]
              : widget.notification.boldedPhrases!.contains(confirmPhrase)
                  ? widget.notification.boldedPhrases
                  : widget.notification.boldedPhrases!
                      .followedBy([confirmPhrase]).toList();
      return '$confirmPhrase $body';
    } else if (widget.notification.acceptDeclineStatus ==
        NotificationAcceptDeclineStatus.accepted) {
      String acceptPhrase = '${AppLanguage.accepted}:';
      widget.notification.boldedPhrases =
          widget.notification.boldedPhrases == null
              ? [acceptPhrase]
              : widget.notification.boldedPhrases!.contains(acceptPhrase)
                  ? widget.notification.boldedPhrases
                  : widget.notification.boldedPhrases!
                      .followedBy([acceptPhrase]).toList();
      return '$acceptPhrase $body';
    } else if (widget.notification.acceptDeclineStatus ==
        NotificationAcceptDeclineStatus.declined) {
      String declinePhrase = '${AppLanguage.declined}:';
      widget.notification.boldedPhrases =
          widget.notification.boldedPhrases == null
              ? [declinePhrase]
              : widget.notification.boldedPhrases!.contains(declinePhrase)
                  ? widget.notification.boldedPhrases
                  : widget.notification.boldedPhrases!
                      .followedBy([declinePhrase]).toList();
      return '$declinePhrase $body';
    }
    return body;
  }

  Widget _cardContent(BuildContext context) {
    double smallButtonWidth = MediaQuery.of(context).size.width * .08;
    double height = MediaQuery.of(context).size.height *
        Dimensions.NOTIFICATION_HEIGHT_FACTOR;
    return Padding(
      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _image(context, height),
          Space(),
          Expanded(
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Space(
                      spacing: Spacing.normal,
                    ),
                    _bodyText,
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: _time,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!widget.notification.isResolved) ...[
            if (widget.notification.type == NotificationType.acceptDecline) ...[
              Column(
                children: [
                  Space(
                    spacing: Spacing.normal,
                  ),
                  Row(
                    children: [
                      _declineButton(context, smallButtonWidth),
                      Space(
                        spacing: Spacing.small,
                      ),
                      _acceptButton(context, smallButtonWidth),
                    ],
                  )
                ],
              )
            ],
            if (widget.notification.type == NotificationType.confirm) ...[
              Column(
                children: [
                  Space(
                    spacing: Spacing.normal,
                  ),
                  _confirmButton(context, smallButtonWidth * 2.2),
                ],
              ),
            ]
          ]
        ],
      ),
    );
  }

  Widget _image(BuildContext context, double height) =>
      widget.notification.image != null
          ? Center(
              // Ensures the image is centered vertically
              child: TappableContainer(
                height: height,
                width: height,
                decoration: BoxDecoration(
                  color: AppColors.mainAccent,
                  borderRadius: BorderRadius.all(
                      Radius.circular(Dimensions.CARD_ROUNDING)),
                  image: widget.notification.image != ''
                      ? DecorationImage(
                          image: NetworkImage(widget.notification.image!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                onTap: () => widget.notification.runNotificationAction(
                    context, widget.notification.onImageClickAction),
                child: widget.notification.image == ''
                    ? Icon(Icons.camera_alt_rounded, color: AppColors.white)
                    : null,
              ),
            )
          : Container(
              height: height,
            );

  Widget get _bodyText => ShowMoreTextDisplayByNumLines(
        fullText: _getFullText,
        startMaxLines: 2,
        fontSize: FontSize.normalPlus,
        retractable: true,
        inlineMore: false,
        moreTextFontSize: FontSize.small,
        boldedPhrases: widget.notification.boldedPhrases,
      );

  Widget get _time => TextDisplay(
        text: widget.notification.timestamp.chatFormatted,
        fontSize: FontSize.smaller,
      );

  Widget _declineButton(context, double width) => TappableContainer(
      onTap: () {
        widget.notification.isResolved = true;
        widget.notification.acceptDeclineStatus =
            NotificationAcceptDeclineStatus.declined;
        setState(() {});
        widget.notification
            .runNotificationAction(context, widget.notification.declineAction);
      },
      height: width,
      width: width,
      decoration: BoxDecoration(
          color: AppColors.stopAccent,
          borderRadius:
              BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))),
      child: Icon(
        Icons.close_rounded,
        color: AppColors.buttonText,
      ));

  Widget _acceptButton(context, double width) => TappableContainer(
      onTap: () {
        widget.notification.isResolved = true;
        widget.notification.acceptDeclineStatus =
            NotificationAcceptDeclineStatus.accepted;
        setState(() {});
        widget.notification
            .runNotificationAction(context, widget.notification.acceptAction);
      },
      height: width,
      width: width,
      decoration: BoxDecoration(
          color: AppColors.acceptGreen,
          borderRadius:
              BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))),
      child: Icon(
        Icons.check_rounded,
        color: AppColors.buttonText,
      ));

  Widget _confirmButton(context, double width) => Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
      child: BaseButton(
        text: AppLanguage.confirm,
        textType: FontSize.large,
        width: width,
        height: width / 2,
        rounding:
            BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
        onTap: () {
          widget.notification.isResolved = true;
          setState(() {});
          widget.notification.runNotificationAction(
              context, widget.notification.confirmAction);
        },
      ));
}
