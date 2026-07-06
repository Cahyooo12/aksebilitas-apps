import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/hive_boxes.dart';
import '../../presentation/home/home_screen.dart';
import '../../presentation/learning/learning_screen.dart';
import '../../presentation/learning/module_content_screen.dart';
import '../../presentation/simulation/simulation_screen.dart';
import '../../presentation/simulation/simulation_active_screen.dart';
import '../../presentation/simulation/simulation_result_screen.dart';
import '../../presentation/progress/progress_screen.dart';
import '../../presentation/info_center/info_center_screen.dart';
import '../../presentation/settings/settings_screen.dart';
import '../../presentation/onboarding/onboarding_screen.dart';

/// Provider router go_router.
final appRouterProvider = Provider<GoRouter>((ref) => _buildRouter());

// ─────────────────────────────────────────────────────────────
// ROUTE NAMES — gunakan konstanta ini, bukan string literal
// ─────────────────────────────────────────────────────────────
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String home = '/';
  static const String learning = '/learning';
  static const String learningContent = '/learning/:moduleId';
  static const String simulation = '/simulation';
  static const String simulationActive = '/simulation/:levelId';
  static const String simulationResult = '/simulation-result';
  static const String progress = '/progress';
  static const String infoCenter = '/info-center';
  static const String settings = '/settings';
}

/// Membangun instance GoRouter.
///
/// Navigasi flat maks. 3 level dari Beranda (PRD 6.2 & Sitemap V2):
///   Beranda → [Belajar | Simulasi | Hasil | Info | Pengaturan]
///
/// Keamanan:
///   • [redirect] guard memastikan pengguna yang belum menyelesaikan
///     onboarding (onboardingDone == false) dipaksa masuk ke OnboardingScreen.
GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final profile = HiveBoxes.getUserProfile();
      final onboardingDone = profile?.onboardingDone ?? false;

      // Jika onboarding belum selesai, paksa ke halaman onboarding
      if (!onboardingDone && state.matchedLocation != AppRoutes.onboarding) {
        return AppRoutes.onboarding;
      }
      // Jika onboarding sudah selesai tapi pengguna mencoba masuk onboarding, kembalikan ke home
      if (onboardingDone && state.matchedLocation == AppRoutes.onboarding) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.learning,
        name: 'learning',
        builder: (context, state) => const LearningScreen(),
        routes: [
          // Sub-route modul content
          GoRoute(
            path: ':moduleId',
            name: 'learningContent',
            builder: (context, state) {
              final moduleId = state.pathParameters['moduleId'] ?? '';
              return ModuleContentScreen(moduleIdName: moduleId);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.simulation,
        name: 'simulation',
        builder: (context, state) => const SimulationScreen(),
        routes: [
          // Sub-route simulation active
          GoRoute(
            path: ':levelId',
            name: 'simulationActive',
            builder: (context, state) {
              final levelId = state.pathParameters['levelId'] ?? '';
              return SimulationActiveScreen(levelName: levelId);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.simulationResult,
        name: 'simulationResult',
        builder: (context, state) => const SimulationResultScreen(),
      ),
      GoRoute(
        path: AppRoutes.progress,
        name: 'progress',
        builder: (context, state) => const ProgressScreen(),
      ),
      GoRoute(
        path: AppRoutes.infoCenter,
        name: 'infoCenter',
        builder: (context, state) => const InfoCenterScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    // Error page jika rute tidak ditemukan (fallback)
    errorBuilder: (context, state) => const HomeScreen(),
  );
}
