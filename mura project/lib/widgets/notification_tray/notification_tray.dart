import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/notification/notification.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/notification_tray/widgets/notification_card.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';
import '../../miscellaneous/constants/dimensions.dart';

class NotificationTray extends StatefulWidget {
  const NotificationTray({super.key, required this.notificationsList});

  final List<MuraNotification> notificationsList;

  @override
  State<NotificationTray> createState() => _NotificationTrayState();
}

class _NotificationTrayState extends State<NotificationTray>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  late UserModel userModel;
  late Database database;
  double factor = 0.55;

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    tabController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return Center(
        child: GlassContainer(
      height: MediaQuery.of(context).size.height * factor,
      opacity: 0.7,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_notificationsTitle, _markAllAsReadButton],
          ),
          Space(),
          _tabs,
          _notificationsListWidget,
          _expandRetractButton,
        ],
      ),
    ));
  }

  Widget get _expandRetractButton => Padding(
        padding: EdgeInsets.only(
            top: Dimensions.SLIM_MARGIN, bottom: Dimensions.THIN_MARGIN),
        child: TappableText(
          text: (factor == 0.55) ? AppLanguage.extend : AppLanguage.retract,
          onTap: () => setState(() {
            factor = (factor == 0.55) ? 0.87 : 0.55;
          }),
          fontColor: FontColor.notificationBlue,
          fontWeight: FontWeight.bold,
        ),
      );

  Widget get _notificationsTitle => TextDisplay(
        text: AppLanguage.notifications,
        fontWeight: FontWeight.bold,
      );

  Widget get _markAllAsReadButton => TappableText(
        text: AppLanguage.markAsRead,
        fontWeight: FontWeight.bold,
        onTap: () => database.markAllUserNotificationsAsRead(),
      );

  Widget get _tabs => Container(
      height: 35,
      decoration: BoxDecoration(
        color: AppColors.feinterDark,
        borderRadius: BorderRadius.circular(
          Dimensions.CARD_ROUNDING,
        ),
      ),
      child: TabBar(
        controller: tabController,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(
            Dimensions.CARD_ROUNDING,
          ),
          color: AppColors.mainAccent,
        ),
        labelColor: FontColor.tab.color,
        indicatorSize: TabBarIndicatorSize.tab,
        unselectedLabelColor: FontColor.tab.color,
        labelStyle: TextStyle(
            fontSize: FontSize.notificationTabTitle.fontSize,
            fontWeight: FontWeight.w600),
        tabs: const [
          Tab(text: AppLanguage.allNotification),
          Tab(text: AppLanguage.requests)
        ],
      ));

  Widget get _notificationsListWidget => Expanded(
      child: Padding(
        padding: EdgeInsets.zero,
        child: TabBarView(
          controller: tabController,
          children: [
            _listTab(widget.notificationsList),
            _listTab(widget.notificationsList.where((notif) => notif.isRequest)), // Requests only
          ],
        ),
      )
    ); 

  Widget _listTab(Iterable<MuraNotification> list) => ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: list.length,
      itemBuilder: (context, index) =>
          NotificationCard(notification: list.elementAt(index)));
}
