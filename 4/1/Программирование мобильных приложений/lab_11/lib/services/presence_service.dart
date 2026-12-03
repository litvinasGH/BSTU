import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

/// Управляет присутствием пользователя в Realtime Database.
/// Для каждой сессии создаётся отдельное соединение; onDisconnect удалит его
/// даже при внезапном закрытии приложения или потере сети.
class PresenceService {
  PresenceService({FirebaseDatabase? database})
      : _database = database ?? FirebaseDatabase.instance;

  final FirebaseDatabase _database;
  StreamSubscription<DatabaseEvent>? _connectionSubscription;
  DatabaseReference? _connectionsRef;
  DatabaseReference? _statusRef;
  DatabaseReference? _connectionRef;
  bool _started = false;

  Future<void> start(String uid, {void Function(bool connected)? onConnectionChanged}) async {
    if (_started) return;
    _started = true;

    _statusRef = _database.ref('status/$uid');
    _connectionsRef = _database.ref('status/$uid/connections');

    final connectedRef = _database.ref('.info/connected');
    _connectionSubscription = connectedRef.onValue.listen((event) async {
      final connected = event.snapshot.value == true;
      onConnectionChanged?.call(connected);
      if (!connected) return;

      try {
        final connection = _connectionsRef!.push();
        _connectionRef = connection;

        await connection.onDisconnect().remove();
        await _statusRef!.child('online').onDisconnect().set(false);
        await _statusRef!.child('lastSeen').onDisconnect().set(ServerValue.timestamp);

        await connection.set(true);
        await _statusRef!.update({
          'online': true,
          'lastSeen': ServerValue.timestamp,
        });
      } catch (_) {
        // Невозможность обновить статус не должна блокировать основное приложение.
      }
    });
  }

  Future<void> stop() async {
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    try {
      await _connectionRef?.remove();
      await _statusRef?.update({
        'online': false,
        'lastSeen': ServerValue.timestamp,
      });
    } catch (_) {
      // onDisconnect остаётся запасным механизмом при обрыве связи.
    }
    _connectionRef = null;
    _started = false;
  }
}
