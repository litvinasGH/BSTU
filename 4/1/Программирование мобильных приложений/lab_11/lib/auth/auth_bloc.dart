import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance,
        super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthUserChanged>(_onUserChanged);
    on<EmailSignInRequested>(_onEmailSignIn);
    on<EmailRegistrationRequested>(_onEmailRegistration);
    on<GoogleSignInRequested>(_onGoogleSignIn);
    on<PasswordResetRequested>(_onPasswordReset);
    on<SignOutRequested>(_onSignOut);
  }

  final FirebaseAuth _auth;
  StreamSubscription<User?>? _authSubscription;
  bool _googleInitialized = false;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.checking));
    await _authSubscription?.cancel();
    _authSubscription = _auth.userChanges().listen(
      (user) => add(AuthUserChanged(user)),
      onError: (Object error) => addError(error),
    );
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    final user = event.user;
    if (user == null) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
      return;
    }
    emit(AuthState(
      status: AuthStatus.authenticated,
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      photoUrl: user.photoURL,
    ));
  }

  Future<void> _onEmailSignIn(
    EmailSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearNotice: true));
    try {
      await _auth.signInWithEmailAndPassword(
        email: event.email.trim(),
        password: event.password,
      );
      await FirebaseAnalytics.instance.logEvent(
        name: 'user_login',
        parameters: const {'method': 'email'},
      );
    } on FirebaseAuthException catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _authError(error)));
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
    }
  }

  Future<void> _onEmailRegistration(
    EmailRegistrationRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearNotice: true));
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: event.email.trim(),
        password: event.password,
      );
      final name = event.name.trim();
      if (name.isNotEmpty) await credential.user?.updateDisplayName(name);
      await FirebaseAnalytics.instance.logSignUp(signUpMethod: 'email');
      await FirebaseAnalytics.instance.logEvent(
        name: 'user_login',
        parameters: const {'method': 'email_registration'},
      );
    } on FirebaseAuthException catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _authError(error)));
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
    }
  }

  Future<void> _onGoogleSignIn(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearNotice: true));
    try {
      final google = GoogleSignIn.instance;
      if (!_googleInitialized) {
        await google.initialize();
        _googleInitialized = true;
      }
      final account = await google.authenticate();
      final authentication = account.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: authentication.idToken,
      );
      await _auth.signInWithCredential(credential);
      await FirebaseAnalytics.instance.logEvent(
        name: 'user_login',
        parameters: const {'method': 'google'},
      );
    } on FirebaseAuthException catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _authError(error)));
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _googleError(error)));
    }
  }

  Future<void> _onPasswordReset(
    PasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearNotice: true));
    try {
      await _auth.sendPasswordResetEmail(email: event.email.trim());
      emit(state.copyWith(
        isLoading: false,
        noticeMessage: 'Ссылка для сброса пароля отправлена на ${event.email}.',
      ));
    } on FirebaseAuthException catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _authError(error)));
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
    }
  }

  Future<void> _onSignOut(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _auth.signOut();
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Email/Password sign-out не зависит от Google SDK.
      }
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
    }
  }

  String _authError(FirebaseAuthException error) => switch (error.code) {
        'email-already-in-use' => 'Аккаунт с таким email уже существует.',
        'invalid-email' => 'Некорректный адрес электронной почты.',
        'weak-password' => 'Слишком простой пароль (минимум 6 символов).',
        'user-not-found' => 'Пользователь с таким email не найден.',
        'wrong-password' || 'invalid-credential' => 'Неверный email или пароль.',
        'user-disabled' => 'Этот аккаунт отключён.',
        'too-many-requests' => 'Слишком много попыток. Попробуйте позже.',
        'network-request-failed' => 'Нет подключения к интернету.',
        'operation-not-allowed' => 'Этот способ входа не включён в Firebase Console.',
        _ => error.message ?? 'Ошибка авторизации (${error.code}).',
      };

  String _googleError(Object error) {
    final message = error.toString();
    if (message.toLowerCase().contains('cancel')) {
      return 'Вход через Google отменён.';
    }
    return 'Не удалось войти через Google: $message';
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    return super.close();
  }
}
