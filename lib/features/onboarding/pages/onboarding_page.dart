import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/gestures.dart' show PointerScrollEvent, PointerSignalEvent;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/core/widgets/status_bar_style.dart';
import 'package:tanampedia/features/onboarding/data/onboarding_slides.dart';
import 'package:tanampedia/features/onboarding/state/onboarding_controller.dart';
import 'package:tanampedia/features/onboarding/widgets/onboarding_dont_show_tile.dart';
import 'package:tanampedia/features/onboarding/widgets/onboarding_page_dots.dart';

class OnboardingPage extends StatefulWidget {
  /// [replay] is true when opened from the drawer instead of on first launch.
  const OnboardingPage({this.replay = false, super.key});

  final bool replay;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _motion;
  late bool _dontShowAgain;
  int _index = 0;
  bool _finishing = false;
  DateTime _lastWheel = DateTime.fromMillisecondsSinceEpoch(0);

  List<OnboardingSlide> get _slides => OnboardingSlides.all;
  bool get _isLast => _index == _slides.length - 1;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: const Duration(seconds: 24));
    _dontShowAgain = widget.replay ? context.read<OnboardingController>().hideNextLaunch : true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion
        ..stop()
        ..value = 0.25;
    } else if (!_motion.isAnimating) {
      _motion.repeat();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _motion.dispose();
    super.dispose();
  }

  double get _page {
    if (_pageController.hasClients && _pageController.position.haveDimensions) {
      return _pageController.page ?? _index.toDouble();
    }
    return _index.toDouble();
  }

  List<Color> _gradientAt(double page) {
    final last = _slides.length - 1;
    final from = page.floor().clamp(0, last);
    final to = page.ceil().clamp(0, last);
    final t = (page - from).clamp(0.0, 1.0);
    return [
      Color.lerp(_slides[from].gradient[0], _slides[to].gradient[0], t)!,
      Color.lerp(_slides[from].gradient[1], _slides[to].gradient[1], t)!,
    ];
  }

  void _next() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _goTo(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  // On web, people try the mouse wheel before dragging. Only vertical wheel
  // is handled here, because the PageView already handles horizontal scroll.
  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final delta = event.scrollDelta;
    if (delta.dx.abs() > delta.dy.abs() || delta.dy.abs() < 8) return;

    final now = DateTime.now();
    if (now.difference(_lastWheel) < const Duration(milliseconds: 500)) return;
    _lastWheel = now;

    if (delta.dy > 0) {
      if (!_isLast) _next();
    } else if (_index > 0) {
      _previous();
    }
  }

  void _previous() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;

    final controller = context.read<OnboardingController>();
    final router = GoRouter.of(context);
    final replay = widget.replay;
    await controller.complete(dontShowAgain: _dontShowAgain);

    // The router, not this page, does the navigating, so it must not depend on
    // this State still being mounted after the await.
    if (replay && router.canPop()) {
      router.pop();
    } else {
      router.go('/forum');
    }
  }

  @override
  Widget build(BuildContext context) {
    // The gradient runs behind the status bar, so its icons must be light.
    return DarkHeaderStatusBar(child: _buildPage(context));
  }

  Widget _buildPage(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _previous();
      },
      child: Scaffold(
        body: AnimatedBuilder(
          animation: _pageController,
          builder: (context, _) {
            final page = _page;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _gradientAt(page),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _TopBar(
                      index: _index,
                      total: _slides.length,
                      showSkip: !_isLast,
                      onSkip: _finish,
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Listener(
                              onPointerSignal: _onPointerSignal,
                              child: ScrollConfiguration(
                                behavior: ScrollConfiguration.of(context).copyWith(
                                  dragDevices: {
                                    PointerDeviceKind.touch,
                                    PointerDeviceKind.mouse,
                                    PointerDeviceKind.trackpad,
                                    PointerDeviceKind.stylus,
                                  },
                                ),
                                child: PageView.builder(
                                  controller: _pageController,
                                  itemCount: _slides.length,
                                  onPageChanged: (value) => setState(() => _index = value),
                                  itemBuilder: (context, i) => _ParallaxPage(
                                    controller: _pageController,
                                    index: i,
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 46),
                                      child: FittedBox(
                                        fit: BoxFit.contain,
                                        child: _slides[i].illustration(_motion),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 10,
                            child: Center(
                              child: _SwipeHint(motion: _motion, visible: _index == 0),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _InfoSheet(
                      slide: _slides[_index],
                      index: _index,
                      page: page,
                      total: _slides.length,
                      isLast: _isLast,
                      replay: widget.replay,
                      dontShowAgain: _dontShowAgain,
                      onDontShowAgainChanged: (value) => setState(() => _dontShowAgain = value),
                      onNext: _next,
                      onSelectPage: _goTo,
                      onFinish: _finish,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.index,
    required this.total,
    required this.showSkip,
    required this.onSkip,
  });

  final int index;
  final int total;
  final bool showSkip;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 12, 0),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Text(
              '${index + 1}/$total',
              style: FontTheme.labelLarge.copyWith(color: BaseColors.white70),
            ),
            const Spacer(),
            AnimatedOpacity(
              opacity: showSkip ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: !showSkip,
                child: TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(foregroundColor: BaseColors.white90),
                  child: Text(
                    'Lewati',
                    style: FontTheme.labelLarge.copyWith(fontSize: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tells first-time users the slides can be swiped. The chevrons light up in
/// turn, pointing the way, and the whole hint fades once they move on.
class _SwipeHint extends StatelessWidget {
  const _SwipeHint({required this.motion, required this.visible});

  final Animation<double> motion;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
          decoration: BoxDecoration(
            color: BaseColors.white10,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: BaseColors.white30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Geser untuk lanjut',
                style: FontTheme.labelLarge.copyWith(fontSize: 12.5, color: BaseColors.white90),
              ),
              const SizedBox(width: 4),
              AnimatedBuilder(
                animation: motion,
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: BaseColors.white100.withValues(alpha: _wave(i)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // One full wave per second (the motion loop lasts 24 s), staggered per chevron.
  double _wave(int i) {
    final phase = (motion.value * 24 - i * 0.22) % 1.0;
    return 0.25 + 0.75 * math.pow(math.sin(math.pi * phase), 2).toDouble();
  }
}

/// Moves the artwork slower than the page itself and fades it out as it
/// leaves, which gives the swipe some depth.
class _ParallaxPage extends StatelessWidget {
  const _ParallaxPage({required this.controller, required this.index, required this.child});

  final PageController controller;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final page = controller.hasClients && controller.position.haveDimensions
            ? (controller.page ?? 0.0)
            : 0.0;
        final delta = index - page;
        return Transform.translate(
          offset: Offset(-delta * 90, 0),
          child: Opacity(
            opacity: (1 - delta.abs() * 0.7).clamp(0.0, 1.0),
            child: Transform.scale(scale: 1 - delta.abs() * 0.1, child: child),
          ),
        );
      },
    );
  }
}

class _InfoSheet extends StatelessWidget {
  const _InfoSheet({
    required this.slide,
    required this.index,
    required this.page,
    required this.total,
    required this.isLast,
    required this.replay,
    required this.dontShowAgain,
    required this.onDontShowAgainChanged,
    required this.onNext,
    required this.onSelectPage,
    required this.onFinish,
  });

  final OnboardingSlide slide;
  final int index;
  final double page;
  final int total;
  final bool isLast;
  final bool replay;
  final bool dontShowAgain;
  final ValueChanged<bool> onDontShowAgainChanged;
  final VoidCallback onNext;
  final ValueChanged<int> onSelectPage;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 28, 24, 20 + bottomInset),
      decoration: BoxDecoration(
        color: BaseColors.raised,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: BaseColors.black20,
            blurRadius: 30,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            // No clipping: the title's ascenders can sit just above its line box.
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [...previous, ?current],
            ),
            child: _SlideText(
              key: ValueKey(index),
              slide: slide,
              isLast: isLast,
              dontShowAgain: dontShowAgain,
              onDontShowAgainChanged: onDontShowAgainChanged,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: OnboardingPageDots(
              count: total,
              position: page,
              onSelected: onSelectPage,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: isLast ? onFinish : onNext,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Row(
                  key: ValueKey(isLast),
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isLast ? (replay ? 'Selesai' : 'Mulai Berkebun') : 'Lanjut',
                      style: FontTheme.titleMedium.copyWith(
                        fontSize: 15,
                        color: BaseColors.white100,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isLast ? Icons.eco_rounded : Icons.arrow_forward_rounded,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideText extends StatelessWidget {
  const _SlideText({
    required this.slide,
    required this.isLast,
    required this.dontShowAgain,
    required this.onDontShowAgainChanged,
    super.key,
  });

  final OnboardingSlide slide;
  final bool isLast;
  final bool dontShowAgain;
  final ValueChanged<bool> onDontShowAgainChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Text(
              slide.title,
              textAlign: TextAlign.center,
              style: FontTheme.headlineLarge.copyWith(
                color: BaseColors.textPrimary,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 66),
            child: Text(
              slide.description,
              textAlign: TextAlign.center,
              style: FontTheme.bodyLarge.copyWith(
                fontSize: 15,
                height: 1.5,
                color: BaseColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: isLast
                ? OnboardingDontShowTile(
                    value: dontShowAgain,
                    onChanged: onDontShowAgainChanged,
                  )
                : Align(
                    alignment: Alignment.center,
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [for (final chip in slide.chips) _InfoChip(chip: chip)],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.chip});

  final OnboardingChip chip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: BaseColors.primary50,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: BaseColors.primary200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(chip.icon, size: 14, color: BaseColors.primary700),
          const SizedBox(width: 6),
          Text(
            chip.label,
            style: FontTheme.labelLarge.copyWith(fontSize: 12, color: BaseColors.primary800),
          ),
        ],
      ),
    );
  }
}
