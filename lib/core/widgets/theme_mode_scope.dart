import 'package:flutter/material.dart';

class ThemeModeScope extends InheritedNotifier<ValueNotifier<ThemeMode>> {
  static final ValueNotifier<ThemeMode> fallbackNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  const ThemeModeScope({
    super.key,
    required ValueNotifier<ThemeMode> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ValueNotifier<ThemeMode> of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeModeScope>();
    return scope?.notifier ?? fallbackNotifier;
  }
}

class ThemeModeToggle extends StatelessWidget {
  const ThemeModeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = ThemeModeScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: IconButton(
        tooltip: isDark ? 'Use light mode' : 'Use dark mode',
        onPressed: () => mode.value = isDark ? ThemeMode.light : ThemeMode.dark,
        icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      ),
    );
  }
}

class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = ThemeModeScope.of(context);

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: mode,
      builder: (context, selectedMode, child) {
        return SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(
              value: ThemeMode.system,
              label: Text(
                'System',
                style: TextStyle(fontSize: 11),
              ),
              icon: Icon(Icons.brightness_auto_outlined),
            ),
            ButtonSegment(
              value: ThemeMode.light,
              label: Text('Light'),
              icon: Icon(Icons.light_mode_outlined),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              label: Text('Dark'),
              icon: Icon(Icons.dark_mode_outlined),
            ),
          ],
          selected: {selectedMode},
          showSelectedIcon: false,
          onSelectionChanged: (selection) {
            mode.value = selection.single;
          },
        );
      },
    );
  }
}
