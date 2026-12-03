import 'package:flutter/material.dart';

import 'newsfeed.dart';

/// Совместимость с прежним маршрутом проекта. Основной интерфейс теперь
/// открывается после Firebase Authentication через NewsFeed.
class SocialHomeScreen extends StatelessWidget {
  const SocialHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const NewsFeed();
}
