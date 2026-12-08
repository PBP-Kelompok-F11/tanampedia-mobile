import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/widgets/main_appbar.dart';
import 'package:tanampedia/core/widgets/main_drawer.dart';
import 'package:tanampedia/core/widgets/main_nav_bar.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: const MainAppBar(),
      endDrawer: const MainDrawer(),
      body: navigationShell,
      bottomNavigationBar: MainNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
