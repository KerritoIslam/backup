import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class _KeepAliveObserver extends WidgetsBindingObserver {
  final BuildContext context;
  final String userid;

  _KeepAliveObserver(this.context, this.userid);
  @override
  didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        updateUserPresence(context, userid, "online");
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.paused:
        updateUserPresence(context, userid, "offline");
        break;
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }
}

void startKeepAlive(BuildContext context, String userid) {
  updateUserPresence(context, userid, "online");
  WidgetsBinding.instance.addObserver(_KeepAliveObserver(context, userid));
}

void updateUserPresence(BuildContext context, String userid, String status) {
  final userDocRef = FirebaseFirestore.instance.collection('users').doc(userid);
  userDocRef.update({
    'status': status,
    'last_seen': FieldValue.serverTimestamp(),
  });
}
