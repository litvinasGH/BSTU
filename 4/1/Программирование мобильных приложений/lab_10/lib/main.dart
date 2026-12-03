import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/social_bloc.dart';
import 'bloc/social_event.dart';
import 'bloc/social_state.dart';
import 'screens/newsfeed.dart';
import 'screens/profile.dart';

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    BlocProvider<SocialBloc>(
      create: (_) => SocialBloc()..add(const SocialDataRequested()),
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      builder: (context, child) {
        return BlocListener<SocialBloc, SocialState>(
          listenWhen: (previous, current) =>
              previous.messageId != current.messageId,
          listener: (context, state) {
            final message = state.operationMessage;
            if (message == null) return;
            rootScaffoldMessengerKey.currentState
              ?..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
          child: child ?? const SizedBox.shrink(),
        );
      },
      initialRoute: '/',
      routes: {
        '/': (context) => const NewsFeed(),
        '/profile': (context) => ProfileScreen(),
      },
    );
  }
}
