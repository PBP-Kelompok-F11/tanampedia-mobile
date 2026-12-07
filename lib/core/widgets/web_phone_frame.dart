import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';

/// On web, when the browser window is wider than a phone, renders [child]
/// inside a fixed-size phone-shaped frame instead of letting it stretch to
/// fill the window. The app isn't built to be responsive yet, so this keeps
/// its layout constraints identical to a real phone regardless of window size.
class WebPhoneFrame extends StatelessWidget {
  const WebPhoneFrame({required this.child, super.key});

  final Widget child;

  static const double _breakpoint = 500;
  static const double _phoneWidth = 390;
  static const double _phoneHeight = 844;
  static const double _bezelThickness = 14;
  static const double _cornerRadius = 40;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;

    final screenSize = MediaQuery.sizeOf(context);
    if (screenSize.width <= _breakpoint) return child;

    return ColoredBox(
      color: BaseColors.grey900,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(_bezelThickness),
          decoration: BoxDecoration(
            color: BaseColors.black100,
            borderRadius: BorderRadius.circular(_cornerRadius),
            boxShadow: [
              BoxShadow(color: BaseColors.black50, blurRadius: 40, spreadRadius: 4),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_cornerRadius - _bezelThickness),
            child: SizedBox(
              width: _phoneWidth,
              height: _phoneHeight,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: const Size(_phoneWidth, _phoneHeight),
                  padding: EdgeInsets.zero,
                  viewInsets: EdgeInsets.zero,
                  viewPadding: EdgeInsets.zero,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
