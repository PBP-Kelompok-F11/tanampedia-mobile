import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show GlobalKey, NavigatorState;
import 'package:tanampedia/core/widgets/home_shell.dart';
import 'package:tanampedia/core/widgets/splash_page.dart';
import 'package:tanampedia/features/auth/pages/auth_page.dart';
import 'package:tanampedia/features/arboretum/pages/arboretum_list_page.dart';
import 'package:tanampedia/features/arboretum/pages/arboretum_page.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/catalog/pages/catalog_detail_page.dart';
import 'package:tanampedia/features/catalog/pages/catalog_page.dart';
import 'package:tanampedia/features/forum/pages/forum_page.dart';
import 'package:tanampedia/features/journal/pages/journal_page.dart';
import 'package:tanampedia/features/leaderboard/pages/leaderboard_page.dart';
import 'package:tanampedia/features/profile/pages/edit_profile_page.dart';
import 'package:tanampedia/features/profile/pages/profile_page.dart';
import 'package:tanampedia/features/quiz/pages/quiz_page.dart';

class RouterService {
  RouterService._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter createRouter(AuthController authController) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/splash',
      refreshListenable: authController,
      redirect: (context, state) {
        final status = authController.status;
        final location = state.matchedLocation;

        if (status == AuthStatus.unknown) {
          return location == '/splash' ? null : '/splash';
        }
        if (status == AuthStatus.unauthenticated) {
          return location == '/auth' ? null : '/auth';
        }
        if (location == '/auth' || location == '/splash') {
          return '/forum';
        }
        return null;
      },
      routes: [
        GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
        GoRoute(path: '/auth', builder: (context, state) => const AuthPage()),
        GoRoute(
          path: '/leaderboard',
          builder: (context, state) => const LeaderboardPage(),
        ),
        GoRoute(
          path: '/arboretum',
          builder: (context, state) => const ArboretumListPage(),
        ),
        // Sibling (not nested) so context.push doesn't also stack a second
        // copy of the list page beneath the viewer.
        GoRoute(
          path: '/arboretum/:slug',
          builder: (context, state) =>
              ArboretumPage(slug: state.pathParameters['slug']!),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfilePage(),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) => const EditProfilePage(),
            ),
          ],
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              HomeShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/forum', builder: (context, state) => const ForumPage()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/journal',
                  builder: (context, state) => const JournalPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/catalog',
                  builder: (context, state) => const CatalogPage(),
                  routes: [
                    GoRoute(
                      path: ':slug',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (context, state) =>
                          CatalogDetailPage(slug: state.pathParameters['slug']!),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/quiz', builder: (context, state) => const QuizPage()),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
