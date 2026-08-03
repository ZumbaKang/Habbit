import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/challenges/challenges_screen.dart';
import '../../features/habits/habits_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/rabbit/adventure_screen.dart';
import '../../features/rabbit/arena_screen.dart';
import '../../features/rabbit/dating_screen.dart';
import '../../features/rabbit/rabbit_screen.dart';
import '../../features/rabbit/store_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/today/today_screen.dart';
import '../constants/app_constants.dart';

GoRouter createRouter(SharedPreferences prefs) {
  final onboarded = prefs.getBool(AppConstants.prefsOnboardedKey) ?? false;

  return GoRouter(
    initialLocation: onboarded ? '/today' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: TodayScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/quests',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: ChallengesScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/rabbit',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: RabbitScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'store',
                    builder: (context, state) => const StoreScreen(),
                  ),
                  GoRoute(
                    path: 'adventures',
                    builder: (context, state) => const AdventureScreen(),
                  ),
                  GoRoute(
                    path: 'dating',
                    builder: (context, state) => const DatingScreen(),
                  ),
                  GoRoute(
                    path: 'arena',
                    builder: (context, state) => const ArenaScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/habits',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: HabitsScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
