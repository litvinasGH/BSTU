import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/social_bloc.dart';
import '../bloc/social_event.dart';
import '../bloc/social_state.dart';

class HiveDiagnosticsScreen extends StatelessWidget {
  const HiveDiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Проверки Hive')),
      body: BlocBuilder<SocialBloc, SocialState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Диагностика хранилища',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Основные Box с пользователями, публикациями, историями и избранным зашифрованы. '
                'Проверка неправильного ключа использует отдельный временный Box и не затрагивает основную базу.',
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: state.maintenanceRunning
                    ? null
                    : () => context.read<SocialBloc>().add(
                          const HiveWrongKeyTestRequested(),
                        ),
                icon: const Icon(Icons.key_off),
                label: const Text('Проверить неправильный ключ'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: state.maintenanceRunning
                    ? null
                    : () => context.read<SocialBloc>().add(
                          const HiveCompactionRequested(),
                        ),
                icon: const Icon(Icons.compress),
                label: const Text('Выполнить compact() для всех Box'),
              ),
              const SizedBox(height: 20),
              if (state.maintenanceRunning) const LinearProgressIndicator(),
              const SizedBox(height: 12),
              const Text('Результат', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SelectableText(
                state.maintenanceResult ??
                    'Выбери проверку. Основные пользовательские данные не изменяются.',
              ),
            ],
          );
        },
      ),
    );
  }
}
