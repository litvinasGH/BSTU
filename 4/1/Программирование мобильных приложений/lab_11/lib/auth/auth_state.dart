import 'package:equatable/equatable.dart';

enum AuthStatus { initial, checking, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    this.isLoading = false,
    this.errorMessage,
    this.noticeMessage,
  });

  final AuthStatus status;
  final String? uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool isLoading;
  final String? errorMessage;
  final String? noticeMessage;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && uid != null;

  AuthState copyWith({
    AuthStatus? status,
    String? uid,
    bool clearUid = false,
    String? email,
    bool clearEmail = false,
    String? displayName,
    bool clearDisplayName = false,
    String? photoUrl,
    bool clearPhotoUrl = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? noticeMessage,
    bool clearNotice = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      uid: clearUid ? null : uid ?? this.uid,
      email: clearEmail ? null : email ?? this.email,
      displayName: clearDisplayName ? null : displayName ?? this.displayName,
      photoUrl: clearPhotoUrl ? null : photoUrl ?? this.photoUrl,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      noticeMessage: clearNotice ? null : noticeMessage ?? this.noticeMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        uid,
        email,
        displayName,
        photoUrl,
        isLoading,
        errorMessage,
        noticeMessage,
      ];
}
