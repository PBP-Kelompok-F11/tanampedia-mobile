import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/widgets/home_shell.dart';
import 'package:tanampedia/core/widgets/splash_page.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/features/auth/pages/auth_page.dart';
import 'package:tanampedia/features/arboretum/pages/arboretum_list_page.dart';
import 'package:tanampedia/features/arboretum/pages/arboretum_page.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/catalog/pages/catalog_detail_page.dart';
import 'package:tanampedia/features/catalog/pages/catalog_page.dart';
import 'package:tanampedia/features/forum/pages/forum_page.dart';
import 'package:tanampedia/features/journal/pages/journal_page.dart';
import 'package:tanampedia/features/journal/pages/journal_detail_page.dart';
import 'package:tanampedia/features/journal/pages/journal_entry_form_page.dart';
import 'package:tanampedia/features/journal/pages/journal_form_page.dart';
import 'package:tanampedia/features/journal/state/journal_route_args.dart';
import 'package:tanampedia/features/journal/state/journal_controller.dart';
import 'package:tanampedia/features/journal/widgets/journal_entry_card.dart';
import 'package:tanampedia/features/journal/widgets/journal_dialogs.dart';
import 'package:tanampedia/features/journal/widgets/journal_filter_sheet.dart';
import 'package:tanampedia/features/leaderboard/pages/leaderboard_page.dart';
import 'package:tanampedia/features/onboarding/pages/onboarding_page.dart';
import 'package:tanampedia/features/onboarding/state/onboarding_controller.dart';
import 'package:tanampedia/features/profile/pages/edit_profile_page.dart';
import 'package:tanampedia/features/profile/pages/profile_page.dart';
import 'package:tanampedia/features/quiz/pages/quiz_page.dart';

class RouterService {
  RouterService._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter createRouter(
    AuthController authController,
    OnboardingController onboardingController,
  ) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/splash',
      refreshListenable: Listenable.merge([authController, onboardingController]),
      redirect: (context, state) {
        final status = authController.status;
        final onboarding = onboardingController.status;
        final location = state.matchedLocation;

        if (status == AuthStatus.unknown || onboarding == OnboardingStatus.unknown) {
          return location == '/splash' ? null : '/splash';
        }
        // First launch: the onboarding comes before login or anything else.
        if (onboarding == OnboardingStatus.pending) {
          return location == '/onboarding' ? null : '/onboarding';
        }
        // Reopened later from the drawer.
        if (location == '/onboarding') {
          return null;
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
        GoRoute(
          path: '/onboarding',
          builder: (context, state) =>
              OnboardingPage(replay: state.uri.queryParameters['replay'] == '1'),
        ),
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
                  builder: (context, state) => JournalPage(
                    controller: context.read<JournalController>(),
                  ),
                  routes: [
                    GoRoute(
                      path: 'filters',
                      parentNavigatorKey: rootNavigatorKey,
                      pageBuilder: (context, state) {
                        final initial = state.extra! as JournalFilters;
                        return CustomTransitionPage<JournalFilters>(
                          key: state.pageKey,
                          opaque: false,
                          barrierDismissible: true,
                          barrierColor: Colors.black54,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Material(
                              color: BaseColors.raised,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(height: 12),
                                  Container(
                                    width: 32,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: BaseColors.grey400,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  JournalFilterSheet(initial: initial),
                                ],
                              ),
                            ),
                          ),
                          transitionsBuilder:
                              (context, animation, secondaryAnimation, child) =>
                                  SlideTransition(
                                    position: animation.drive(
                                      Tween<Offset>(
                                        begin: const Offset(0, 1),
                                        end: Offset.zero,
                                      ).chain(
                                        CurveTween(curve: Curves.easeOutCubic),
                                      ),
                                    ),
                                    child: child,
                                  ),
                        );
                      },
                    ),
                    GoRoute(
                      path: 'confirm-delete',
                      parentNavigatorKey: rootNavigatorKey,
                      pageBuilder: (context, state) =>
                          CustomTransitionPage<bool>(
                            key: state.pageKey,
                            opaque: false,
                            barrierDismissible: true,
                            barrierColor: Colors.black54,
                            child: Center(
                              child: JournalDeleteConfirmDialog(
                                args: state.extra! as JournalDeleteRouteArgs,
                              ),
                            ),
                            transitionsBuilder: (context, animation,
                                    secondaryAnimation, child) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                          ),
                    ),
                    GoRoute(
                      path: 'create',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (context, state) => JournalFormPage(
                        controller: context.read<JournalController>(),
                      ),
                    ),
                    GoRoute(
                      path: ':journalId/edit',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (context, state) {
                        final args = state.extra! as JournalRouteArgs;
                        return JournalFormPage(
                          controller: context.read<JournalController>(),
                          journal: args.journal!,
                        );
                      },
                    ),
                    GoRoute(
                      path: ':journalId/entries/new',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (context, state) => JournalEntryFormPage(
                        controller: context.read<JournalController>(),
                        journalId: state.pathParameters['journalId']!,
                      ),
                    ),
                    GoRoute(
                      path: ':journalId/entries/:entryId/edit',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (context, state) {
                        final args = state.extra! as JournalRouteArgs;
                        return JournalEntryFormPage(
                          controller: context.read<JournalController>(),
                          journalId: state.pathParameters['journalId']!,
                          entry: args.entry!,
                        );
                      },
                    ),
                    GoRoute(
                      path: ':journalId/entries/:entryId/photo',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (context, state) => JournalEntryPhotoPage(
                        entry: (state.extra! as JournalRouteArgs).entry!,
                      ),
                    ),
                    GoRoute(
                      path: ':journalId',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (context, state) => JournalDetailPage(
                        controller: context.read<JournalController>(),
                        journalId: state.pathParameters['journalId']!,
                      ),
                    ),
                  ],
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
