import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/school_config.dart';
import 'core/constants/app_theme.dart';
import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi konfigurasi identitas sekolah, local storage & HTTP client
  await SchoolConfig.load();
  await StorageService.init();
  ApiClient.init();

  runApp(
    const ProviderScope(
      child: SimSmkApp(),
    ),
  );
}

/// Custom scroll behavior agar mouse drag & mousewheel berjalan mulus di Windows Desktop & Web
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class SimSmkApp extends ConsumerWidget {
  const SimSmkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: SchoolConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scrollBehavior: const AppScrollBehavior(),
      routerConfig: router,
    );
  }
}
