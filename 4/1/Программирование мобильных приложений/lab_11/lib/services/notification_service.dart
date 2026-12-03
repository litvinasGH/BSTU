import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  NotificationService({FirebaseMessaging? messaging})
      : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;
  StreamSubscription<String>? _tokenSubscription;
  String? lastToken;

  Future<String?> initializeForUser(
    String uid, {
    void Function(String token)? onTokenChanged,
  }) async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return null;
    }

    final token = await _messaging.getToken();
    if (token != null) {
      lastToken = token;
      await _saveToken(uid, token);
      onTokenChanged?.call(token);
    }

    await _tokenSubscription?.cancel();
    _tokenSubscription = _messaging.onTokenRefresh.listen((newToken) async {
      lastToken = newToken;
      await _saveToken(uid, newToken);
      onTokenChanged?.call(newToken);
    });
    return token;
  }

  Future<void> _saveToken(String uid, String token) async {
    final safeId = token.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('private')
        .doc('devices')
        .collection('tokens')
        .doc(safeId)
        .set({
      'token': token,
      'platform': 'android',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    _tokenSubscription = null;
  }
}
