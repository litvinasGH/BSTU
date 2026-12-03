import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth/auth_bloc.dart';
import 'auth/auth_event.dart';
import 'auth/auth_state.dart';
import 'bloc/social_bloc.dart';
import 'bloc/social_event.dart';
import 'bloc/social_state.dart';
import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'screens/newsfeed.dart';
import 'screens/profile.dart';

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Notification payload в фоне Android показывает системная служба FCM.
  // Здесь оставляем точку входа для дальнейшей фоновой обработки data payload.
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  FirebaseMessaging.onMessage.listen((message) {
    final title =
        message.notification?.title ?? message.data['title']?.toString();
    final body = message.notification?.body ?? message.data['body']?.toString();
    final text = [
      title,
      body,
    ].where((value) => value != null && value.isNotEmpty).join('\n');
    if (text.isNotEmpty) {
      rootScaffoldMessengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  });
  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    FirebaseAnalytics.instance.logEvent(name: 'notification_opened');
  });

  runApp(
    BlocProvider<AuthBloc>(
      create: (_) => AuthBloc()..add(const AuthStarted()),
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState.status == AuthStatus.initial ||
            authState.status == AuthStatus.checking) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        if (!authState.isAuthenticated) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: rootScaffoldMessengerKey,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF168D79),
              ),
              useMaterial3: true,
            ),
            home: const AuthScreen(),
          );
        }

        return BlocProvider<SocialBloc>(
          key: ValueKey(authState.uid),
          create: (_) => SocialBloc(
            uid: authState.uid!,
            email: authState.email ?? '',
            displayName: authState.displayName ?? '',
            photoUrl: authState.photoUrl,
          )..add(const SocialDataRequested()),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: rootScaffoldMessengerKey,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF168D79),
              ),
              useMaterial3: true,
            ),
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
              '/profile': (context) {
                final args = ModalRoute.of(context)?.settings.arguments;
                if (args is Map<String, String>) {
                  return ProfileScreen(
                    name: args['name'],
                    image: args['image'],
                  );
                }
                return const ProfileScreen();
              },
            },
          ),
        );
      },
    );
  }
}
