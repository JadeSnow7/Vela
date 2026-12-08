import '../../features/account/about_page.dart';
import '../../features/companion/companion_page.dart';
import '../../features/report/weekly_page.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/journal/presentation/crisis_support_page.dart';
import '../../features/journal/presentation/journal_composer_page.dart';
import '../../features/journal/presentation/journal_detail_page.dart';
import '../../features/onboarding/presentation/onboarding_controller.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/onboarding/presentation/profile_card_page.dart';
import '../../features/past/past_page.dart';
import '../../features/tarot/presentation/reading_page.dart';
import '../../features/tarot/presentation/unlock_page.dart';
import '../../features/today/today_page.dart';
import '../../features/tomorrow/tomorrow_page.dart';
import 'home_shell.dart';

final routerProvider = Provider((ref) {
  final router = GoRouter(
    initialLocation: '/today',
    redirect: (_, state) {
      final hasProfile = ref.read(userProfileProvider) != null;
      final onboarding = state.uri.path == '/onboarding';
      if (!hasProfile &&
          (!onboarding || state.uri.queryParameters.containsKey('edit'))) {
        return '/onboarding';
      }
      if (hasProfile &&
          onboarding &&
          state.uri.queryParameters['edit'] != '1') {
        return '/today';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/about', builder: (_, _) => const AboutPage()),
      GoRoute(
        path: '/onboarding',
        builder: (_, state) => OnboardingPage(
          initialProfile: state.uri.queryParameters['edit'] == '1'
              ? ref.read(userProfileProvider)
              : null,
        ),
      ),
      GoRoute(
        path: '/profile-card',
        builder: (_, _) => const ProfileCardPage(),
      ),
      GoRoute(
        path: '/journal/new',
        builder: (_, _) => const JournalComposerPage(),
      ),
      GoRoute(
        path: '/journal/:id',
        builder: (_, state) => JournalDetailPage(state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/crisis-support',
        builder: (_, _) => const CrisisSupportPage(),
      ),
      GoRoute(
        path: '/tarot/unlock',
        builder: (_, state) =>
            UnlockPage(fromFollowup: state.extra == 'followup'),
      ),
      GoRoute(
        path: '/tarot/reading/:id',
        builder: (_, state) => ReadingPage(
          state.pathParameters['id']!,
          generate: state.extra == true,
        ),
      ),
      GoRoute(
        path: '/companion/:targetType/:targetId',
        builder: (_, s) => CompanionPage(
          s.pathParameters['targetType']!,
          s.pathParameters['targetId']!,
        ),
      ),
      GoRoute(path: '/report/weekly', builder: (_, _) => const WeeklyPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/past', builder: (_, _) => const PastPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/today', builder: (_, _) => const TodayPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tomorrow',
                builder: (_, _) => const TomorrowPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.listen(
    userProfileProvider.select((profile) => profile != null),
    (_, _) => router.refresh(),
  );
  ref.onDispose(router.dispose);
  return router;
});
