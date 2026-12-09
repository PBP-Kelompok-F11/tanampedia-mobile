import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/widgets/status_bar_style.dart';

SystemUiOverlayStyle _styleUnder(WidgetTester tester, Type owner) {
  final region = find.descendant(
    of: find.byType(owner),
    matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
  );
  return tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(region.first).value;
}

void main() {
  group('status bar style', () {
    testWidgets('DarkHeaderStatusBar uses light icons and leaves the navigation bar alone', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: DarkHeaderStatusBar(child: Scaffold(body: SizedBox()))),
      );

      final style = _styleUnder(tester, DarkHeaderStatusBar);
      expect(style.statusBarIconBrightness, Brightness.light);
      expect(style.systemNavigationBarColor, isNull);
    });

    testWidgets('icons turn dark once the header has scrolled past, and back again', (tester) async {
      final headerKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: ScrollAwareHeaderStatusBar(
            headerKey: headerKey,
            child: Scaffold(
              body: ListView(
                children: [
                  SizedBox(key: headerKey, height: 300),
                  for (var i = 0; i < 10; i++) const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ),
      );

      expect(_styleUnder(tester, ScrollAwareHeaderStatusBar).statusBarIconBrightness, Brightness.light);

      await tester.drag(find.byType(ListView), const Offset(0, -150));
      await tester.pump();
      expect(
        _styleUnder(tester, ScrollAwareHeaderStatusBar).statusBarIconBrightness,
        Brightness.light,
        reason: 'the header still covers the status bar',
      );

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();
      expect(_styleUnder(tester, ScrollAwareHeaderStatusBar).statusBarIconBrightness, Brightness.dark);

      await tester.drag(find.byType(ListView), const Offset(0, 800));
      await tester.pump();
      expect(_styleUnder(tester, ScrollAwareHeaderStatusBar).statusBarIconBrightness, Brightness.light);
    });
  });
}
