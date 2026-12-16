import 'package:flutter/material.dart';
import 'package:mura/objects/notification/actions/action_methods/program/accept_decline_believer_request.dart';
import 'package:mura/objects/notification/actions/action_methods/program/accept_motivator_request.dart';
import 'package:mura/objects/notification/actions/action_methods/program/decline_motivator_request.dart';
import 'package:mura/objects/notification/actions/action_methods/program/go_to_program.dart';
import 'package:mura/objects/notification/actions/action_methods/program/go_to_sesh.dart';
import 'package:mura/objects/notification/actions/action_methods/program/open_vaudeo_log.dart';
import 'package:mura/objects/notification/enums/notification_action.dart';
import 'package:mura/objects/notification/notification.dart';
import 'action_methods/program/client_approve_plan.dart';
import 'action_methods/program/client_decline_plan.dart';
import 'action_methods/program/go_to_profile.dart';

void actionController(
  BuildContext context,
  NotificationAction? action, 
  Map<String, dynamic>? actionArguments,
  MuraNotification notification,
) {
  switch(action) {
    case NotificationAction.goToProgram:
      goToProgram(context, actionArguments); break;
    case NotificationAction.goToSesh:
      goToSesh(context, actionArguments); break;
    case NotificationAction.clientApproveProgramPlan:
      clientApproveProgramPlan(context, actionArguments, notification); break;
    case NotificationAction.clientDeclineProgramPlan:
      clientDeclineProgramPlan(context, actionArguments, notification); break;
    case NotificationAction.acceptMotivatorInvite:
      acceptMotivatorRequest(context, actionArguments, notification); break;
    case NotificationAction.declineMotivatorInvite:
      declineMotivatorRequest(context, actionArguments, notification); break;
    case NotificationAction.confirmMotivator:
      confirmMotivatorRequest(context, actionArguments, notification); break;
    case NotificationAction.acceptBelieverInvite:
      acceptBelieverRequest(context, actionArguments, notification); break;
    case NotificationAction.declineBelieverInvite:
      declineBelieverRequest(context, actionArguments, notification); break;
    case NotificationAction.goToProfile:
      goToProfile(context, actionArguments); break;
    case NotificationAction.openCallerVaudeolog:
      openVaudeoLog(context, true); break;
    case NotificationAction.openReceiverVaudeoLog:
      openVaudeoLog(context, false); break;
    default: break;
  }
}