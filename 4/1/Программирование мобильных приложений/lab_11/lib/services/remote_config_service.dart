import 'package:firebase_remote_config/firebase_remote_config.dart';

class RemoteConfigValues {
  const RemoteConfigValues({required this.likeEnabled, required this.feedColor});

  final bool likeEnabled;
  final String feedColor;
}

class RemoteConfigService {
  RemoteConfigService({FirebaseRemoteConfig? remoteConfig})
      : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance;

  final FirebaseRemoteConfig _remoteConfig;

  Future<RemoteConfigValues> initialize() async {
    await _remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 20),
      // Короткий интервал удобен для демонстрации лабораторной.
      // Для production лучше увеличить его.
      minimumFetchInterval: const Duration(minutes: 5),
    ));

    await _remoteConfig.setDefaults(const {
      'like_enabled': true,
      'feed_color': '#2196F3',
    });

    try {
      await _remoteConfig.fetchAndActivate();
    } catch (_) {
      // При отсутствии сети остаются defaults или последняя активированная
      // конфигурация из локального кеша Remote Config.
    }

    return currentValues;
  }

  RemoteConfigValues get currentValues => RemoteConfigValues(
        likeEnabled: _remoteConfig.getBool('like_enabled'),
        feedColor: _remoteConfig.getString('feed_color'),
      );

  Stream<RemoteConfigValues> get updates async* {
    await for (final _ in _remoteConfig.onConfigUpdated) {
      await _remoteConfig.activate();
      yield currentValues;
    }
  }
}
