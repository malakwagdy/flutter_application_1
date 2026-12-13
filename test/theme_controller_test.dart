import 'package:flutter/material.dart';
import 'package:flutter_application_1/state/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ThemeController', () {
    test('one toggle gives dark mode', () {
      final controller = ThemeController();
      controller.toggle();
      expect(controller.mode, ThemeMode.dark);
    });

    test('toggle notifies its listeners', () {
      final controller = ThemeController();
      var calls = 0;
      controller.addListener(() => calls++);
      controller.toggle();
      expect(calls, 1);
    });
  });
}
