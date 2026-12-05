import 'package:flutter/material.dart';
import 'package:kazumi/theme/apple_design.dart';

const double tonalCardRadius = 20;

class TonalCard extends StatelessWidget {
  const TonalCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final highContrast = AppleMotion.highContrast(context);
    final radius = BorderRadius.circular(tonalCardRadius);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppleSurfaceStyles.cardFill(colors, brightness),
        borderRadius: radius,
        border: Border.all(
          color: AppleSurfaceStyles.hairlineBorder(
            colors,
            brightness,
            highContrast: highContrast,
          ),
          width: highContrast ? 1.1 : 0.8,
        ),
        boxShadow: AppleSurfaceStyles.cardShadow(brightness),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
