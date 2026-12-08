import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/widgets/home_shell.dart';
import 'package:tanampedia/core/widgets/main_nav_bar.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/journal/data/journal_repository.dart';
import 'package:tanampedia/features/journal/pages/journal_page.dart';
import 'package:tanampedia/features/journal/state/journal_controller.dart';

class _FakeJournalRepository extends JournalRepository {
  @override
  Future<List<PlantJournal>> list({
    required bool mine,
    String search = '',
    String status = 'all',
    String sort = 'latest',
    bool likedOnly = false,
  }) async => [];
}

void main() {
  testWidgets('HomeShell extends body behind transparent MainNavBar', (
    tester,
  ) async {
    const bodyKey = Key('shell-body');
    const fabKey = Key('nested-fab');

    final router = GoRouter(
      initialLocation: '/a',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              HomeShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/a',
                  builder: (context, state) {
                    final fabBottomOffset =
                        (MediaQuery.paddingOf(context).bottom -
                                MediaQuery.viewPaddingOf(context).bottom)
                            .clamp(0.0, double.infinity);
                    return Scaffold(
                      key: bodyKey,
                      body: const SizedBox.expand(),
                      floatingActionButton: Padding(
                        padding: EdgeInsets.only(bottom: fabBottomOffset),
                        child: FloatingActionButton(
                          key: fabKey,
                          onPressed: () {},
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/b',
                  builder: (context, state) => const SizedBox.shrink(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/c',
                  builder: (context, state) => const SizedBox.shrink(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/d',
                  builder: (context, state) => const SizedBox.shrink(),
                ),
              ],
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthController>(
        create: (_) => AuthController(),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final shellScaffold = tester.widget<Scaffold>(
      find.descendant(
        of: find.byType(HomeShell),
        matching: find.byType(Scaffold),
      ).first,
    );
    expect(shellScaffold.extendBody, isTrue);

    final curvedBar = tester.widget<CurvedNavigationBar>(
      find.byType(CurvedNavigationBar),
    );
    expect(curvedBar.backgroundColor, Colors.transparent);

    final bodyRect = tester.getRect(find.byKey(bodyKey));
    final navRect = tester.getRect(find.byType(MainNavBar));
    final fabRect = tester.getRect(find.byKey(fabKey));

    // Body extends all the way down behind the navbar so content shows through
    // the transparent curve instead of the Scaffold background color.
    expect(bodyRect.bottom, equals(navRect.bottom));
    // Nested Scaffold FAB stays cleanly above the navbar.
    expect(fabRect.bottom, lessThanOrEqualTo(navRect.top));
  });

  testWidgets('JournalPage renders search TextField cleanly inside HomeShell', (
    tester,
  ) async {
    final journalController = JournalController(
      repository: _FakeJournalRepository(),
    );
    addTearDown(journalController.dispose);

    final router = GoRouter(
      initialLocation: '/journal',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              HomeShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/forum',
                  builder: (context, state) => const SizedBox.shrink(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/journal',
                  builder: (context, state) =>
                      JournalPage(controller: journalController),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/catalog',
                  builder: (context, state) => const SizedBox.shrink(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/quiz',
                  builder: (context, state) => const SizedBox.shrink(),
                ),
              ],
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthController>(
        create: (_) => AuthController(),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Cari jurnal'), findsOneWidget);
  });
}
