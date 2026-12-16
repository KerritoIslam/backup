import 'package:flutter/material.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/web_view.dart';

launchWebViewUrl(context,
    {bool muraPolicies = false,
    TabController? tabController,
    required String url}) {
  if (url.isEmpty) {
    tabController?.animateTo(1);
  } else {
    AppDialog.glassDialog(context,
        roundTop: false,
        roundBottom: false,
        fullScreen: true,
        content: WebView(
          url: url,
          muraPolicies: muraPolicies,
        ));
  }
}
