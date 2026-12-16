/*
==============================================================
  We are not using thi widget anymore so I have commented it out
  but we can use it in the future if we need to
  This widget is used to show the family profile
===============================================================
*/


// import 'package:flutter/material.dart';
// import 'package:mura/miscellaneous/constants/app_language.dart';
// import 'package:mura/miscellaneous/constants/dimensions.dart';
// import 'package:mura/objects/user_info.dart';
// import 'package:mura/screens/profile/tab_contents/main_profile_content/main_profile_content.dart';
// import 'package:mura/widgets/pages.dart';
// import 'package:geolocator/geolocator.dart';

// class FamilyProfile extends StatefulWidget {
//   const FamilyProfile({
//     super.key,
//     required this.userInfo,
//     required this.refreshPage,
//     this.onUserbelieve,
//     this.onUserDisbelieve,
//     required this.currentPosition,
//   });
//   final Position currentPosition;
//   final UserInfo userInfo;
//   final VoidCallback refreshPage;
//   final VoidCallback? onUserbelieve;
//   final VoidCallback? onUserDisbelieve;

//   @override
//   State<FamilyProfile> createState() => _FamilyProfileState();
// }

// class _FamilyProfileState extends State<FamilyProfile>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;

//   @override
//   void initState() {
//     _tabController = TabController(length: 2, initialIndex: 0, vsync: this);
//     super.initState();
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return TabbedPage(
//       tabController: _tabController,
//       rightAction: RightAction.notifications,
//       secondAction: SecondAction.pchat,
//       padding: EdgeInsets.only(
//         top: Dimensions.PAGE_PADDING,
//         bottom: Dimensions.SLIM_MARGIN,
//       ),
//       tabTitles: const [
//         Tab(text: AppLanguage.yours),
//         Tab(text: AppLanguage.family),
//       ],
//       tabContent: [
//         MainProfileContent(
//           tabController: _tabController,
//           userInfo: widget.userInfo,
//         ),
//         MainProfileContent(
//           tabController: _tabController,
//           userInfo: widget.userInfo,
//         ),
//       ],
//     );
//   }
// }
