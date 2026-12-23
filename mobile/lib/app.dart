import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/routing/app_gate.dart';
import 'package:bimbingan_online/core/routing/app_navigator.dart';
import 'package:bimbingan_online/core/storage/session_store.dart';
import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/theme/app_theme.dart';
import 'package:bimbingan_online/features/notifications/notification_router.dart';
import 'package:bimbingan_online/features/notifications/push_service.dart';
import 'package:bimbingan_online/models/user_model.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/providers/notification_provider.dart';
import 'package:bimbingan_online/providers/offline_provider.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:bimbingan_online/services/download_service.dart';
import 'package:bimbingan_online/services/firebase_auth_service.dart';
import 'package:bimbingan_online/services/offline_db.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BimbinganApp extends StatefulWidget {
  const BimbinganApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  State<BimbinganApp> createState() => _BimbinganAppState();
}

class _BimbinganAppState extends State<BimbinganApp> {
  late final ApiClient _api;
  late final AppServices _services;
  late final DownloadService _downloads;
  late final OfflineProvider _offline;
  late final NotificationProvider _notifications;
  late final PushService _push;
  late final AuthProvider _auth;

  @override
  void initState() {
    super.initState();
    _api = ApiClient(tokenProvider: () async {
      final user = FirebaseAuth.instance.currentUser;
      return user == null ? null : await user.getIdToken();
    });
    _services = AppServices(_api);
    _downloads = DownloadService(_api);
    _offline = OfflineProvider(OfflineDb(), _downloads);
    _notifications = NotificationProvider(_services.notifications);
    _push = PushService(_services.notifications)
      ..onOpen = NotificationRouter.open
      ..onForeground = _onForegroundMessage;
    _auth = AuthProvider(
      services: _services,
      store: SessionStore(widget.prefs),
      firebase: FirebaseAuthService(),
      push: _push,
    )
      ..onSessionStarted = _onSessionStarted
      ..onSessionEnded = _onSessionEnded;
    _api.onUnauthorized = _auth.handleUnauthorized;
    _auth.bootstrap();
  }

  void _onSessionStarted(UserModel user) {
    _offline.load(user.id);
    _notifications.refreshUnread();
  }

  void _onSessionEnded() {
    _offline.reset();
    _notifications.clear();
  }

  void _onForegroundMessage(RemoteMessage message) {
    _notifications.refreshUnread();
    final info = message.notification;
    AppNavigator.messenger.currentState?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(info?.title ?? 'Notifikasi baru'),
        action: SnackBarAction(
          label: 'Buka',
          onPressed: () => NotificationRouter.open(Map<String, dynamic>.from(message.data)),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _auth.dispose();
    _notifications.dispose();
    _offline.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: _api),
        Provider<AppServices>.value(value: _services),
        Provider<DownloadService>.value(value: _downloads),
        ChangeNotifierProvider<AuthProvider>.value(value: _auth),
        ChangeNotifierProvider<NotificationProvider>.value(value: _notifications),
        ChangeNotifierProvider<OfflineProvider>.value(value: _offline),
      ],
      child: MaterialApp(
        title: 'Bimbingan Online',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        navigatorKey: AppNavigator.key,
        scaffoldMessengerKey: AppNavigator.messenger,
        home: const AppGate(),
      ),
    );
  }
}

/// Ditampilkan bila Firebase belum dikonfigurasi (google-services.json belum dipasang).
class SetupErrorApp extends StatelessWidget {
  const SetupErrorApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.settings_suggest_outlined, size: 48, color: AppColors.warning),
                const SizedBox(height: 16),
                const Text('Firebase belum dikonfigurasi', style: AppText.heading),
                const SizedBox(height: 8),
                const Text(
                  'Jalankan flutterfire configure di folder proyek, pastikan google-services.json ada di android/app, lalu jalankan ulang aplikasi.',
                  style: AppText.bodyMuted,
                ),
                const SizedBox(height: 16),
                Text(message, style: AppText.caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
