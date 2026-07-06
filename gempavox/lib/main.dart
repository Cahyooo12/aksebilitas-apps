import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/local/hive_boxes.dart';
import 'presentation/settings/settings_provider.dart';

/// Entry-point GEMPAVOX V2.
///
/// Kecepatan Startup (PRD 9.1):
///   • Inisialisasi Hive, orientasi layar, dan bar status berjalan paralel
///     asinkron menggunakan Future.wait untuk performa cold start optimal (< 2 detik).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  await Future.wait([
    // Kunci ke portrait agar narasi audio selalu relevan dengan layout.
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
    // Inisialisasi Hive lokal aman (AES Encrypted)
    HiveBoxes.init(),
  ]);

  runApp(
    const ProviderScope(
      child: GempavoxApp(),
    ),
  );
}

/// Root widget GEMPAVOX.
class GempavoxApp extends ConsumerWidget {
  const GempavoxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'GEMPAVOX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode, // Diatur secara live dari preferensi user kontras tinggi
      routerConfig: router,
    );
  }
}
