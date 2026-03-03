import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/focus/presentation/screens/focus_screen.dart';
import '../../features/journal/presentation/screens/journal_entry_screen.dart';
import '../../features/journal/presentation/screens/journal_screen.dart';
import '../../features/legal/presentation/screens/about_screen.dart';
import '../../features/legal/presentation/screens/privacy_policy_screen.dart';
import '../../features/legal/presentation/screens/terms_screen.dart';
import '../../features/settings/presentation/providers/settings_provider.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/sleep/presentation/screens/sleep_log_screen.dart';
import '../../features/sleep/presentation/screens/sleep_screen.dart';
import '../../features/stress/presentation/screens/stress_screen.dart';
import '../../features/subscription/presentation/screens/paywall_screen.dart';
import '../../shared/layouts/main_scaffold.dart';

abstract class AppRoutes {
  static const onboarding   = '/onboarding';
  static const dashboard    = '/dashboard';
  static const sleep        = '/sleep';
  static const sleepLog     = '/sleep/log';
  static const stress       = '/stress';
  static const focus        = '/focus';
  static const journal      = '/journal';
  static const journalEntry = '/journal/entry';
  static const analytics    = '/analytics';
  static const settings     = '/settings';
  static const paywall      = '/paywall';
  static const privacy      = '/privacy';
  static const terms        = '/terms';
  static const about        = '/about';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final onboardingDone = ref.watch(onboardingDoneProvider);

  return GoRouter(
    initialLocation: AppRoutes.onboarding,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isDone = onboardingDone.valueOrNull ?? false;
      final onOnboarding = state.uri.path == AppRoutes.onboarding;

      if (onboardingDone.isLoading) return null;
      if (isDone && onOnboarding) return AppRoutes.dashboard;
      if (!isDone && !onOnboarding) return AppRoutes.onboarding;

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      // Paywall (full screen, not in shell)
      GoRoute(
        path: AppRoutes.paywall,
        builder: (_, __) => const PaywallScreen(),
      ),
      // Legal screens (full screen)
      GoRoute(
        path: AppRoutes.privacy,
        builder: (_, __) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (_, __) => const TermsScreen(),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (_, __) => const AboutScreen(),
      ),
      ShellRoute(
        builder: (_, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.sleep,
            builder: (_, __) => const SleepScreen(),
            routes: [
              GoRoute(
                path: 'log',
                builder: (_, __) => const SleepLogScreen(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.stress,
            builder: (_, __) => const StressScreen(),
          ),
          GoRoute(
            path: AppRoutes.focus,
            builder: (_, __) => const FocusScreen(),
          ),
          GoRoute(
            path: AppRoutes.journal,
            builder: (_, __) => const JournalScreen(),
            routes: [
              GoRoute(
                path: 'entry',
                builder: (_, state) => JournalEntryScreen(
                  entryId: state.uri.queryParameters['id'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.analytics,
            builder: (_, __) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (_, __) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});