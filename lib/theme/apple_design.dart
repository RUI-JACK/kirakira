import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// Physics and accessibility helpers modeled after Apple's Fluid Interfaces.
abstract final class AppleMotion {
  /// Critically damped default UI spring (damping ratio 1.0, response ~0.32s).
  static final SpringDescription uiSpring = SpringDescription.withDampingRatio(
    mass: 1.0,
    stiffness: 380.0,
    ratio: 1.0,
  );

  /// Snappy tactile press-down spring for zero-latency pointer-down response.
  static final SpringDescription pressSpring =
      SpringDescription.withDampingRatio(
        mass: 1.0,
        stiffness: 720.0,
        ratio: 0.96,
      );

  /// Gentle momentum spring for physical release and floating sheets.
  static final SpringDescription releaseSpring =
      SpringDescription.withDampingRatio(
        mass: 1.0,
        stiffness: 440.0,
        ratio: 0.84,
      );

  /// Sheet presentation spring (damping ratio ~0.86, response ~0.30s).
  static final SpringDescription sheetSpring =
      SpringDescription.withDampingRatio(
        mass: 1.0,
        stiffness: 430.0,
        ratio: 0.86,
      );

  static const Duration quickFade = Duration(milliseconds: 180);
  static const Duration standardFade = Duration(milliseconds: 240);

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static bool highContrast(BuildContext context) =>
      MediaQuery.highContrastOf(context);

  /// Exponential-decay momentum projection from WWDC Designing Fluid Interfaces.
  static double project(
    double initialVelocity, {
    double decelerationRate = 0.998,
  }) =>
      (initialVelocity / 1000.0) * decelerationRate / (1.0 - decelerationRate);

  /// Soft boundary resistance curve.
  static double rubberband(
    double overshoot,
    double dimension, {
    double constant = 0.55,
  }) {
    if (dimension <= 0) return 0;
    return (overshoot * dimension * constant) /
        (dimension + constant * overshoot.abs());
  }
}

/// Translucent material hierarchy: heavier weights separate structural regions,
/// lighter weights highlight floating interactive elements.
enum AppleMaterialWeight { light, regular, thick, chrome }

/// Shared surface colors, specular borders, and layered ambient shadows
/// derived from the active [ColorScheme] so Little Prince, custom, OLED, and
/// dynamic palettes all stay cohesive.
abstract final class AppleSurfaceStyles {
  static Color hairlineBorder(
    ColorScheme colors,
    Brightness brightness, {
    bool highContrast = false,
  }) {
    if (highContrast) {
      return colors.outline.withValues(alpha: 0.72);
    }
    return brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.095)
        : colors.onSurface.withValues(alpha: 0.075);
  }

  static Color specularHighlight(
    ColorScheme colors,
    Brightness brightness, {
    bool highContrast = false,
  }) {
    if (highContrast) {
      return colors.outline.withValues(alpha: 0.85);
    }
    return brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.82);
  }

  static Color posterRim(Brightness brightness) => brightness == Brightness.dark
      ? Colors.white.withValues(alpha: 0.10)
      : Colors.black.withValues(alpha: 0.06);

  static Color cardFill(ColorScheme colors, Brightness brightness) {
    if (brightness == Brightness.dark && colors.surface == Colors.black) {
      return const Color(0xFF101521);
    }
    return brightness == Brightness.dark
        ? colors.surfaceContainerLow
        : colors.surfaceContainerLowest;
  }

  static Color elevatedCardFill(ColorScheme colors, Brightness brightness) {
    if (brightness == Brightness.dark && colors.surface == Colors.black) {
      return const Color(0xFF141B29);
    }
    return brightness == Brightness.dark
        ? colors.surfaceContainer
        : colors.surfaceContainerLowest;
  }

  static List<BoxShadow> cardShadow(
    Brightness brightness, {
    bool hovered = false,
  }) {
    if (brightness == Brightness.dark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: hovered ? 0.38 : 0.24),
          blurRadius: hovered ? 24 : 14,
          offset: Offset(0, hovered ? 10 : 5),
        ),
      ];
    }
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: hovered ? 0.085 : 0.042),
        blurRadius: hovered ? 24 : 14,
        offset: Offset(0, hovered ? 10 : 4),
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: hovered ? 0.04 : 0.02),
        blurRadius: hovered ? 6 : 3,
        offset: const Offset(0, 1),
      ),
    ];
  }

  static List<BoxShadow> floatingShadow(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.44),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.24),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];
    }
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.09),
        blurRadius: 26,
        offset: const Offset(0, 10),
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ];
  }
}

/// Translucent frosted glass layer modeled after Apple's vibrant materials.
/// Never place over live video output (avoid Impeller saveLayer over video).
class AppleGlassSurface extends StatelessWidget {
  const AppleGlassSurface({
    super.key,
    required this.child,
    this.weight = AppleMaterialWeight.regular,
    this.borderRadius = BorderRadius.zero,
    this.border,
    this.tint,
    this.padding,
    this.elevated = false,
    this.enableBlur = true,
  });

  final Widget child;
  final AppleMaterialWeight weight;
  final BorderRadius borderRadius;
  final BoxBorder? border;
  final Color? tint;
  final EdgeInsetsGeometry? padding;
  final bool elevated;
  final bool enableBlur;

  double get _blurSigma => switch (weight) {
    AppleMaterialWeight.light => 14.0,
    AppleMaterialWeight.regular => 20.0,
    AppleMaterialWeight.chrome => 24.0,
    AppleMaterialWeight.thick => 28.0,
  };

  Color _fillColor(
    ColorScheme colors,
    Brightness brightness,
    bool highContrast,
  ) {
    if (tint != null) return tint!;
    final isDark = brightness == Brightness.dark;
    final isOled = isDark && colors.surface == Colors.black;
    if (highContrast) {
      return isDark ? colors.surfaceContainer : colors.surfaceContainerLowest;
    }
    return switch (weight) {
      AppleMaterialWeight.light =>
        isDark
            ? (isOled ? const Color(0xFF1A2233) : colors.surfaceContainerHigh)
                  .withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.76),
      AppleMaterialWeight.regular =>
        isDark
            ? (isOled ? const Color(0xFF111722) : colors.surfaceContainerLow)
                  .withValues(alpha: 0.80)
            : colors.surface.withValues(alpha: 0.82),
      AppleMaterialWeight.chrome =>
        isDark
            ? (isOled ? const Color(0xFF0E1420) : colors.surfaceContainerLow)
                  .withValues(alpha: 0.86)
            : colors.surfaceContainerLow.withValues(alpha: 0.84),
      AppleMaterialWeight.thick =>
        isDark
            ? (isOled ? const Color(0xFF121826) : colors.surfaceContainerLow)
                  .withValues(alpha: 0.90)
            : colors.surfaceContainerLowest.withValues(alpha: 0.90),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final highContrast = AppleMotion.highContrast(context);
    final fill = _fillColor(colors, brightness, highContrast);
    final resolvedBorder =
        border ??
        Border.all(
          color: AppleSurfaceStyles.hairlineBorder(
            colors,
            brightness,
            highContrast: highContrast,
          ),
          width: highContrast ? 1.2 : 0.8,
        );

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: borderRadius,
        border: resolvedBorder,
      ),
      child: padding != null
          ? Padding(padding: padding!, child: child)
          : child,
    );

    if (enableBlur && !highContrast) {
      content = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
          child: content,
        ),
      );
    } else if (borderRadius != BorderRadius.zero) {
      content = ClipRRect(borderRadius: borderRadius, child: content);
    }

    if (!elevated) return content;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppleSurfaceStyles.floatingShadow(brightness),
      ),
      child: content,
    );
  }
}

/// Interruptible, physics-driven tactile wrapper responding immediately on
/// pointer-down and softly lifting on desktop hover.
class AppleSpringPress extends StatefulWidget {
  const AppleSpringPress({
    super.key,
    required this.child,
    this.pressedScale = 0.968,
    this.hoverScale = 1.016,
    this.enableHover = true,
    this.enabled = true,
    this.onHoverChanged,
  });

  final Widget child;
  final double pressedScale;
  final double hoverScale;
  final bool enableHover;
  final bool enabled;
  final ValueChanged<bool>? onHoverChanged;

  @override
  State<AppleSpringPress> createState() => _AppleSpringPressState();
}

class _AppleSpringPressState extends State<AppleSpringPress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: 1.0,
  );
  bool _pressed = false;
  bool _hovered = false;

  void _animateTo(double target, SpringDescription spring) {
    if (!mounted) return;
    if (AppleMotion.reduceMotion(context)) {
      _scale.value = 1.0;
      return;
    }
    _scale.animateWith(
      SpringSimulation(spring, _scale.value, target, _scale.velocity),
    );
  }

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    _pressed = value;
    final target = value
        ? widget.pressedScale
        : (_hovered && widget.enableHover ? widget.hoverScale : 1.0);
    _animateTo(
      target,
      value ? AppleMotion.pressSpring : AppleMotion.releaseSpring,
    );
  }

  void _setHovered(bool value) {
    if (!widget.enabled || !widget.enableHover || _hovered == value) return;
    _hovered = value;
    widget.onHoverChanged?.call(value);
    if (!_pressed) {
      _animateTo(value ? widget.hoverScale : 1.0, AppleMotion.uiSpring);
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: AnimatedBuilder(
          animation: _scale,
          child: widget.child,
          builder: (context, child) {
            final value = _scale.value;
            if ((value - 1.0).abs() < 0.0005) {
              return child!;
            }
            return Transform.scale(
              scale: value,
              alignment: Alignment.center,
              child: child,
            );
          },
        ),
      ),
    );
  }
}

/// Soft scroll-edge feather that replaces harsh 1px divider lines under sticky
/// translucent bars.
class AppleScrollEdgeFade extends StatelessWidget {
  const AppleScrollEdgeFade({
    super.key,
    this.height = 14,
    this.color,
  });

  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final base = color ?? Theme.of(context).scaffoldBackgroundColor;
    return IgnorePointer(
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                base.withValues(alpha: 0.72),
                base.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
