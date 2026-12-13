import 'package:flutter/material.dart';
import 'package:flutter_application_1/state/theme_controller.dart';
import 'package:provider/provider.dart';

class DarkModeTile extends StatelessWidget {
  const DarkModeTile({super.key});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Dark Mode'),
      value: context.watch<ThemeController>().mode == ThemeMode.dark,
      onChanged: (_) => context.read<ThemeController>().toggle(),
    );
  }
}
