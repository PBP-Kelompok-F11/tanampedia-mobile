import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/journal/state/journal_controller.dart';
import 'package:tanampedia/features/journal/state/journal_route_args.dart';
import 'package:tanampedia/features/journal/widgets/journal_feed_tab.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key, this.controller});

  final JournalController? controller;

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage>
    with SingleTickerProviderStateMixin {
  late final JournalController _controller;
  late final TabController _tabs;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ??
        JournalController(
          tokenProvider: () => context.read<AuthController>().token,
        );
    _tabs = TabController(length: 2, vsync: this)..addListener(_selectTab);
    _controller.ensureFeed(false);
  }

  void _selectTab() {
    if (_index == _tabs.index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _index = _tabs.index);
    _controller.ensureFeed(_index == 1);
  }

  @override
  void dispose() {
    _tabs.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _createJournal() {
    context.push<void>(
      '/journal/create',
      extra: JournalRouteArgs(controller: _controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fabBottomOffset =
        (MediaQuery.paddingOf(context).bottom -
                MediaQuery.viewPaddingOf(context).bottom)
            .clamp(0.0, double.infinity);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: BaseColors.raised,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TabBar(
                    controller: _tabs,
                    indicatorColor: BaseColors.primary600,
                    indicatorWeight: 3,
                    indicatorSize: TabBarIndicatorSize.label,
                    dividerColor: BaseColors.border,
                    labelColor: BaseColors.primary700,
                    unselectedLabelColor: BaseColors.grey600,
                    labelStyle: text.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    tabs: const [
                      Tab(text: 'For You'),
                      Tab(text: 'My Journal'),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  JournalFeedTab(
                    controller: _controller,
                    mine: false,
                    onCreate: _createJournal,
                  ),
                  JournalFeedTab(
                    controller: _controller,
                    mine: true,
                    onCreate: _createJournal,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _index == 0
          ? null
          : ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                final feed = _controller.feed(true);
                final empty =
                    feed.journals.isEmpty &&
                    feed.search.isEmpty &&
                    feed.status == 'all' &&
                    !feed.likedOnly;
                if (!feed.loaded ||
                    feed.needsSignIn ||
                    feed.error != null ||
                    empty ||
                    MediaQuery.viewInsetsOf(context).bottom > 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.only(bottom: fabBottomOffset),
                  child: FloatingActionButton.extended(
                    backgroundColor: BaseColors.primary700,
                    foregroundColor: BaseColors.raised,
                    onPressed: _createJournal,
                    icon: const Icon(Icons.add),
                    label: const Text('Buat jurnal'),
                  ),
                );
              },
            ),
    );
  }
}
