import 'package:flutter/material.dart';
import 'package:kazumi/theme/apple_design.dart';

/// Switches to the opposite of the currently displayed brightness with a
/// smooth, reduced-motion-safe icon transition.
class ThemeModeToggle extends StatelessWidget {
  const ThemeModeToggle({super.key, required this.onChanged});

  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = AppleMotion.reduceMotion(context);
    return IconButton(
      tooltip: isDark ? '切换至浅色模式' : '切换至深色模式',
      icon: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : AppleMotion.standardFade,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          if (reduceMotion) return child;
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.82, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
        child: Icon(
          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey(isDark),
          size: 21,
        ),
      ),
      onPressed: () => onChanged(isDark ? ThemeMode.light : ThemeMode.dark),
    );
  }
}
