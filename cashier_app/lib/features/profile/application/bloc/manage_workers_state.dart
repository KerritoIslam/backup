part of 'manage_workers_cubit.dart';

class ManageWorkersState extends Equatable {
  final String searchQuery;
  final List<AppUser> searchResults;
  /// Each sent invitation contains: id, toUserId, toUserName, status, timestamp
  final List<Map<String, dynamic>> sentInvitations;
  /// Each received invitation contains: id, fromUserId, fromUserName, status, timestamp
  final List<Map<String, dynamic>> receivedInvitations;
  final bool loading;
  final String? error;

  const ManageWorkersState({
    required this.searchQuery,
    required this.searchResults,
    required this.sentInvitations,
    required this.receivedInvitations,
    required this.loading,
    this.error,
  });

  factory ManageWorkersState.initial() => const ManageWorkersState(
        searchQuery: '',
        searchResults: [],
        sentInvitations: [],
        receivedInvitations: [],
        loading: false,
        error: null,
      );

  ManageWorkersState copyWith({
    String? searchQuery,
    List<AppUser>? searchResults,
    List<Map<String, dynamic>>? sentInvitations,
    List<Map<String, dynamic>>? receivedInvitations,
    bool? loading,
    String? error,
  }) {
    return ManageWorkersState(
      searchQuery: searchQuery ?? this.searchQuery,
      searchResults: searchResults ?? this.searchResults,
      sentInvitations: sentInvitations ?? this.sentInvitations,
      receivedInvitations: receivedInvitations ?? this.receivedInvitations,
      loading: loading ?? this.loading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
        searchQuery,
        searchResults,
        sentInvitations,
        receivedInvitations,
        loading,
        error,
      ];
} 