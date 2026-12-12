import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_mobileprogramming/state/theme_controller.dart';
import 'package:lab2_mobileprogramming/widgets/dark_mode_tile.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Dark mode switch toggles the theme', (tester) async {
    final controller = ThemeController();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(
          home: Scaffold(body: DarkModeTile()),
        ),
      ),
    );

    expect(find.text('Dark mode'), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    expect(controller.mode, ThemeMode.dark);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
  });

  testWidgets('Tapping the dark mode switch twice gives light mode again',
      (tester) async {
    final controller = ThemeController();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(
          home: Scaffold(body: DarkModeTile()),
        ),
      ),
    );

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    expect(controller.mode, ThemeMode.light);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
  });
}
