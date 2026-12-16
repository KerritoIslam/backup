import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/services/worker_earnings_service.dart';
import 'package:cashier/services/worker_management_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

part 'manage_workers_state.dart';

class ManageWorkersCubit extends Cubit<ManageWorkersState> {
  final String currentUserId;
  final String currentUserRole;
  Timer? _debounce;

  ManageWorkersCubit({required this.currentUserId, required this.currentUserRole})
      : super(ManageWorkersState.initial());

  void searchUsers(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    emit(state.copyWith(searchQuery: query, loading: true));
    
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      if (query.isEmpty) {
        emit(state.copyWith(searchResults: [], loading: false));
        return;
      }
      try {
        // Use the new service to get invitable users
        final results = await WorkerManagementService.getInvitableUsers(currentUserId, query);
        emit(state.copyWith(searchResults: results, loading: false));
      } catch (e) {
        print('Firestore searchUsers error: $e');
        emit(state.copyWith(error: e.toString(), loading: false));
      }
    });
  }

  Future<void> sendInvitation(AppUser toUser) async {
    if (currentUserRole != 'admin') return;
    emit(state.copyWith(loading: true));
    try {
      final success = await WorkerManagementService.sendInvitation(currentUserId, toUser.uid);
      if (success) {
        emit(state.copyWith(loading: false));
        fetchSentInvitations();
      } else {
        emit(state.copyWith(error: 'دعوة معلقة موجودة بالفعل', loading: false));
      }
    } catch (e) {
      emit(state.copyWith(error: e.toString(), loading: false));
    }
  }

  Future<void> fetchSentInvitations() async {
    try {
      print('Fetching sent invitations for user: $currentUserId');
      final invitations = await WorkerManagementService.getSentInvitations(currentUserId);
      print('Sent invitations count: ${invitations.length}');
      emit(state.copyWith(sentInvitations: invitations));
    } catch (e) {
      print('Error fetching sent invitations: $e');
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> fetchReceivedInvitations() async {
    try {
      print('Fetching received invitations for user: $currentUserId');
      final invitations = await WorkerManagementService.getReceivedInvitations(currentUserId);
      print('Received invitations count: ${invitations.length}');
      emit(state.copyWith(receivedInvitations: invitations));
    } catch (e) {
      print('Error fetching received invitations: $e');
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> acceptInvitation(String invitationId) async {
    if (currentUserRole != 'worker') return;
    emit(state.copyWith(loading: true));
    try {
      final success = await WorkerManagementService.acceptInvitation(invitationId, currentUserId);
      if (success) {
        // Initialize worker earnings tracking when a worker accepts an invitation
        try {
          await WorkerEarningsService.initializeWorkerEarnings(currentUserId);
          print('Initialized earnings tracking for worker: $currentUserId');
        } catch (e) {
          print('Error initializing worker earnings: $e');
          // Don't fail the invitation acceptance if earnings initialization fails
        }
      }
      
      emit(state.copyWith(loading: false));
      fetchReceivedInvitations();
    } catch (e) {
      emit(state.copyWith(error: e.toString(), loading: false));
    }
  }

  Future<void> rejectInvitation(String invitationId) async {
    if (currentUserRole != 'worker') return;
    emit(state.copyWith(loading: true));
    try {
      await WorkerManagementService.rejectInvitation(invitationId, currentUserId);
      emit(state.copyWith(loading: false));
      fetchReceivedInvitations();
    } catch (e) {
      emit(state.copyWith(error: e.toString(), loading: false));
    }
  }

  Future<void> cancelInvitation(String invitationId) async {
    if (currentUserRole != 'admin') return;
    emit(state.copyWith(loading: true));
    try {
      await WorkerManagementService.cancelInvitation(invitationId, currentUserId);
      emit(state.copyWith(loading: false));
      fetchSentInvitations();
    } catch (e) {
      emit(state.copyWith(error: e.toString(), loading: false));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }

  // Helpers for UI status color/label
  static Color statusColor(String status, {bool isExpired = false}) {
    if (isExpired) return const Color(0xFF9E9E9E); // grey for expired
    
    switch (status) {
      case 'pending':
        return const Color(0xFFFFC107); // yellow
      case 'accepted':
        return const Color(0xFF4CAF50); // green
      case 'rejected':
        return const Color(0xFFF44336); // red
      case 'canceled':
        return const Color(0xFF9C27B0); // purple
      case 'expired':
        return const Color(0xFF9E9E9E); // grey
      default:
        return const Color(0xFF9E9E9E); // grey
    }
  }
  
  static String statusLabel(String status, {bool isExpired = false}) {
    if (isExpired) return 'منتهية الصلاحية';
    
    switch (status) {
      case 'pending':
        return 'بانتظار القبول';
      case 'accepted':
        return 'تم القبول';
      case 'rejected':
        return 'مرفوضة';
      case 'canceled':
        return 'ملغية';
      case 'expired':
        return 'منتهية الصلاحية';
      default:
        return status;
    }
  }
} 