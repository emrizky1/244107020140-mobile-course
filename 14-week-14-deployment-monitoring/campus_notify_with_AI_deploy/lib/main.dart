import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'dart:ui';

import 'ai/ai_service.dart';
import 'features/chat/data/repositories/ai_repository_impl.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/notifications/presentation/pages/home_page.dart';
import 'features/notifications/presentation/pages/announcement_page.dart';
import 'features/notes/data/notes_database.dart';
import 'features/notes/data/repositories/note_repository_impl.dart';
import 'features/notes/presentation/pages/notes_page.dart';
import 'features/notes/presentation/providers/notes_providers.dart';
import 'features/chat/presentation/pages/chat_screen.dart';
import 'features/chat/presentation/providers/chat_provider.dart';
import 'features/notifications/data/services/push_service.dart';
import 'routing/routes.dart';

const _sendTelemetryValidationError = bool.fromEnvironment(
  'TELEMETRY_VALIDATION',
  defaultValue: false,
);

final routerProvider = Provider<GoRouter>((ref) {
  // Memicu redirect ulang saat status login berubah.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggedIn = ref.read(authStateProvider).value ?? false;
      final goingLogin = state.matchedLocation == Routes.login;

      if (!loggedIn && !goingLogin) return Routes.login;
      if (loggedIn && goingLogin) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.login, builder: (_, _) => const LoginPage()),
      GoRoute(path: Routes.home, builder: (_, _) => const HomePage()),
      GoRoute(path: Routes.notes, builder: (_, _) => const NotesPage()),
      GoRoute(path: Routes.chat, builder: (_, _) => const ChatScreen()),
      GoRoute(
        path: Routes.announcementById,
        builder: (_, state) =>
            AnnouncementPage(id: state.pathParameters['id'] ?? ''),
      ),
    ],
  );
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
  registerBackgroundHandler(); // sebelum runApp

  await requestNotificationPermission();

  runApp(
    ProviderScope(
      overrides: [
        noteRepositoryProvider.overrideWithValue(
          NoteRepositoryImpl(openDb: openNotesDatabase),
        ),
        aiRepositoryProvider.overrideWith((ref) {
          final service = AiService();
          ref.onDispose(service.dispose);
          return AiRepositoryImpl(service);
        }),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    // Setelah frame pertama, router sudah siap dipakai untuk navigasi.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await FirebaseAnalytics.instance.logEvent(name: 'beta_app_started');
      if (_sendTelemetryValidationError) {
        await FirebaseCrashlytics.instance.recordError(
          Exception('Controlled Week 14 telemetry validation'),
          StackTrace.current,
          reason: 'Synthetic non-fatal test error; contains no user data',
          fatal: false,
        );
      }
      final router = ref.read(routerProvider);
      final apiClient = ref.read(apiClientProvider);
      await initFcmToken(
        onToken: (token) => sendTokenToBackend(apiClient, token),
      );
      await initLocalNotifications(onTap: router.go);
      listenForeground(router.go);
      await handleTerminated(router.go);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(routerConfig: ref.watch(routerProvider));
  }
}
