import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:mura/controllers/vaudeo_call_methods.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/call_model.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/screens/vaudeo/screens/pickup/pickup_screen.dart';

class VaudeoPickupLayout extends StatefulWidget {
  const VaudeoPickupLayout({required this.scaffold,this.resizeToAvoidBottomInset = true,this.isNotification=false, super.key});

  final Widget scaffold;
  final bool isNotification;
  final bool resizeToAvoidBottomInset;
  @override
  State<VaudeoPickupLayout> createState() => _VaudeoPickupLayoutState();
}

class _VaudeoPickupLayoutState extends State<VaudeoPickupLayout> {
  final callMethods = CallMethods();

  @override
  initState() {
    super.initState();
    if(widget.isNotification){
      FlutterRingtonePlayer().stop();
    }
    addPostFrameCallback();
  }

  late StreamSubscription callStreamSubscription;
  late Call call;
  bool incomingCall = false;

  addPostFrameCallback() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UserModel user = UserModel.of(context);
      callStreamSubscription =
          callMethods.callStream(uid: user.userId).listen((DocumentSnapshot snapshot) {
        if (snapshot.data() != null) {
          call = Call.fromMap(snapshot.data() as Map<String, dynamic>);
          setState(() {
            incomingCall = true;
          });
        } else {
          setState(() {
            incomingCall = false;
          });
        }
      });
    });
  }

  @override
  dispose() {
    callStreamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: Stack(
        children: [
          Image.asset(Assets.app_background),
          widget.scaffold,
          if (incomingCall && !call.hasDialed) VaudeoPickupScreen(call: call, isNotification: widget.isNotification)
        ],
      ),
    );
  }
}
