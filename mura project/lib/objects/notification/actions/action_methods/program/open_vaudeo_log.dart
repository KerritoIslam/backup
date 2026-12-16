import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'vaudeo_log/vaudeo_log_list_widget.dart';

void openVaudeoLog(
    BuildContext context, bool isCaller) => SlidingPopUp.baseSlidingPopUp(
      context,
      VaudeoLogListView(isCaller:isCaller),
      title: AppLanguage.vaudeoLog,
      SlidingPopUpHeight.almostFull);
