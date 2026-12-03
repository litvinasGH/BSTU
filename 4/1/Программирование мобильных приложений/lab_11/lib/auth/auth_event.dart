import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
  @override
  List<Object?> get props => [];
}

class AuthUserChanged extends AuthEvent {
  const AuthUserChanged(this.user);
  final User? user;
  @override
  List<Object?> get props => [user?.uid, user?.email, user?.displayName, user?.photoURL];
}

class EmailSignInRequested extends AuthEvent {
  const EmailSignInRequested({required this.email, required this.password});
  final String email;
  final String password;
  @override
  List<Object?> get props => [email, password];
}

class EmailRegistrationRequested extends AuthEvent {
  const EmailRegistrationRequested({
    required this.name,
    required this.email,
    required this.password,
  });
  final String name;
  final String email;
  final String password;
  @override
  List<Object?> get props => [name, email, password];
}

class GoogleSignInRequested extends AuthEvent {
  const GoogleSignInRequested();
  @override
  List<Object?> get props => [];
}

class PasswordResetRequested extends AuthEvent {
  const PasswordResetRequested(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

class SignOutRequested extends AuthEvent {
  const SignOutRequested();
  @override
  List<Object?> get props => [];
}
