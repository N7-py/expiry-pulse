import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'services/purchase_service.dart';
import 'screens/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = StorageService();
  final notifications = NotificationService();
  final purchases = PurchaseService();

  // Storage works everywhere; native services only on mobile/desktop
  await storage.init();

  if (!kIsWeb) {
    try {
      await notifications.init();
    } catch (_) {}
    try {
      await purchases.init();
    } catch (_) {}
  }

  runApp(ExpiryPulseApp(
    storage: storage,
    notifications: notifications,
    isPro: purchases.isPro,
  ));
}

class ExpiryPulseApp extends StatelessWidget {
  final StorageService storage;
  final NotificationService notifications;
  final bool isPro;

  const ExpiryPulseApp({
    super.key,
    required this.storage,
    required this.notifications,
    required this.isPro,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ExpiryPulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        fontFamily: 'SF Pro Display',
      ),
      home: DashboardScreen(
        storage: storage,
        notifications: notifications,
        isPro: isPro,
      ),
    );
  }
}
