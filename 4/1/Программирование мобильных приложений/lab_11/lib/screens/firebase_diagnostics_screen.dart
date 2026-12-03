import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/social_bloc.dart';
import '../bloc/social_state.dart';

/// Диагностический экран ЛР11–12: показывает состояние Firebase-сервисов,
/// источник данных Firestore и FCM-токен для отправки тестового сообщения.
class FirebaseDiagnosticsScreen extends StatelessWidget {
  const FirebaseDiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Диагностика Firebase')),
      body: BlocBuilder<SocialBloc, SocialState>(
        builder: (context, state) {
          final token = state.fcmToken;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StatusTile(
                title: 'Cloud Firestore',
                value: state.isFromCache ? 'Чтение из локального кеша' : 'Подключение / синхронизация',
                icon: Icons.cloud_outlined,
                color: state.isFromCache ? Colors.orange : Colors.green,
              ),
              _StatusTile(
                title: 'Realtime Database',
                value: state.realtimeConnected ? 'Соединение установлено' : 'Нет соединения',
                icon: Icons.sync,
                color: state.realtimeConnected ? Colors.green : Colors.orange,
              ),
              _StatusTile(
                title: 'Remote Config',
                value: 'Like: ${state.likeEnabled ? "включён" : "отключён"}; цвет: ${state.feedColor}',
                icon: Icons.tune,
                color: Colors.blue,
              ),
              const SizedBox(height: 18),
              const Text('FCM Token', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              const SizedBox(height: 8),
              SelectableText(token ?? 'Токен ещё не получен. Проверь Google Play Services и разрешение на уведомления.'),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: token == null ? null : () => Clipboard.setData(ClipboardData(text: token)),
                icon: const Icon(Icons.copy),
                label: const Text('Скопировать FCM Token'),
              ),
              const SizedBox(height: 18),
              const Text(
                'Проверка push: скопируй токен, открой Firebase Console → Messaging → Create campaign / Test on device и отправь тестовое уведомление. Для отображения на телефоне приложение должно быть свёрнуто; при открытом приложении сообщение выводится внутри приложения.',
                style: TextStyle(color: Colors.blueGrey, height: 1.4),
              ),
              const SizedBox(height: 18),
              const Text(
                'Firestore на Android использует локальный кеш: чтение из кеша и записи при отсутствии сети будут синхронизированы после восстановления подключения.',
                style: TextStyle(color: Colors.blueGrey, height: 1.4),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({required this.title, required this.value, required this.icon, required this.color});
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}
