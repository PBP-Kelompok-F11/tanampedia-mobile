import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

// Only the status bar fields are set, so the navigation bar is left alone.
const _lightIcons = SystemUiOverlayStyle(
  statusBarColor: Color(0x00000000),
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

const _darkIcons = SystemUiOverlayStyle(
  statusBarColor: Color(0x00000000),
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
);

/// For screens whose top is a dark gradient: the gradient draws behind the
/// status bar, so its icons must be light.
class DarkHeaderStatusBar extends StatelessWidget {
  const DarkHeaderStatusBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(value: _lightIcons, child: child);
  }
}

/// Like [DarkHeaderStatusBar], for screens where the gradient header scrolls
/// away with the content. Once the header has left the status bar, the icons
/// turn dark so they stay readable over the light content that follows.
class ScrollAwareHeaderStatusBar extends StatefulWidget {
  const ScrollAwareHeaderStatusBar({required this.headerKey, required this.child, super.key});

  /// Key of the gradient header, used to measure when it has scrolled past.
  final GlobalKey headerKey;
  final Widget child;

  @override
  State<ScrollAwareHeaderStatusBar> createState() => _ScrollAwareHeaderStatusBarState();
}

class _ScrollAwareHeaderStatusBarState extends State<ScrollAwareHeaderStatusBar> {
  bool _pastHeader = false;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) return false;

    final headerHeight = widget.headerKey.currentContext?.size?.height ?? 0;
    final statusBarHeight = MediaQuery.paddingOf(context).top;
    final past = notification.metrics.pixels > headerHeight - statusBarHeight - 4;
    if (past != _pastHeader) setState(() => _pastHeader = past);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _pastHeader ? _darkIcons : _lightIcons,
        child: widget.child,
      ),
    );
  }
}
