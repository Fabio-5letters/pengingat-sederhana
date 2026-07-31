import 'package:flutter/material.dart';

class ThemeModeNotifier extends ValueNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light);

  void toggle() {
    value = value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

class ThemeModeProvider extends InheritedNotifier<ThemeModeNotifier> {
  const ThemeModeProvider({
    super.key,
    required ThemeModeNotifier notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ThemeModeNotifier of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<ThemeModeProvider>();
    assert(provider != null, 'No ThemeModeProvider found in context');
    return provider!.notifier!;
  }
}
