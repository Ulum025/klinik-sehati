import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'config/app_theme.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/auth_screens.dart';
import 'screens/auth/splash_onboarding_screens.dart';
import 'screens/pasien/pasien_shell.dart';
import 'services/notification_service.dart';
import 'services/sqlite_klinik_repository.dart';
import 'state/klinik_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi notifikasi lokal perangkat (F6)
  await NotificationService.instance.init();

  // Penyimpanan utama: SQLite asli (10 tabel relasional sesuai ERD Figma).
  // Bekerja di Android/iOS (sqflite), Web (WASM), dan Windows/desktop (FFI).
  final repo = SqliteKlinikRepository();
  final controller = KlinikController(repo, enableAutoSync: true);
  runApp(KlinikSehatiApp(controller: controller));
  await controller.init();
}

class KlinikSehatiApp extends StatelessWidget {
  const KlinikSehatiApp({super.key, required this.controller});

  final KlinikController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: SehatiTheme.build(),
      home: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final Widget screen;
          final String keyName;
          if (controller.isLoading) {
            keyName = 'splash';
            screen = const SplashScreen();
          } else if (!controller.hasSeenOnboarding && !controller.isLoggedIn) {
            keyName = 'onboarding';
            screen = OnboardingScreen(controller: controller);
          } else if (!controller.isLoggedIn) {
            keyName = 'login';
            screen = LoginScreen(controller: controller);
          } else if (controller.isAdmin) {
            keyName = 'admin';
            screen = AdminShell(controller: controller);
          } else {
            keyName = 'pasien';
            screen = PasienShell(controller: controller);
          }
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 360),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(key: ValueKey(keyName), child: screen),
          );
        },
      ),
    );
  }
}
