import 'package:flutter/material.dart';
import 'package:flutter_application_1/state/theme_controller.dart';
import 'package:flutter_application_1/widgets/dark_mode_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Dark mode switch toggles the theme', (tester) async {
    final controller = ThemeController();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(home: Scaffold(body: DarkModeTile())),
      ),
    );
    expect(find.text('Dark Mode'), findsOneWidget);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    expect(controller.mode, ThemeMode.dark);
    final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isTrue);
  });
}
