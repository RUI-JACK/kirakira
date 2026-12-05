import 'package:flutter/material.dart';
import 'package:kazumi/theme/apple_design.dart';

/// Colours from the user-supplied Little Prince illustration, refined with
/// Apple-style luminance hierarchy, specular borders, and optical typography.
/// Kept separate from storage, controllers and playback code.
const littlePrinceSeedColor = Color(0xFF596A45);
const littlePrinceArtwork = 'assets/images/little_prince_theme.jpg';
const littlePrinceDarkArtwork = 'assets/images/little_prince_night.jpg';

ColorScheme littlePrinceColorScheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return ColorScheme.fromSeed(
    seedColor: littlePrinceSeedColor,
    brightness: brightness,
  ).copyWith(
    primary: dark ? const Color(0xFFEED37E) : littlePrinceSeedColor,
    onPrimary: dark ? const Color(0xFF2B220A) : Colors.white,
    primaryContainer: dark ? const Color(0xFF42381E) : const Color(0xFFE3EDCF),
    onPrimaryContainer: dark
        ? const Color(0xFFFAEBBA)
        : const Color(0xFF28361B),
    secondary: dark ? const Color(0xFFE9DB90) : const Color(0xFF6A5F22),
    onSecondary: dark ? const Color(0xFF332D0A) : Colors.white,
    secondaryContainer: dark
        ? const Color(0xFF433D1E)
        : const Color(0xFFF6EEB2),
    onSecondaryContainer: dark
        ? const Color(0xFFF8F0BC)
        : const Color(0xFF3F3810),
    tertiary: dark ? const Color(0xFFD5C8E2) : const Color(0xFF6B607A),
    onTertiary: dark ? const Color(0xFF342842) : Colors.white,
    tertiaryContainer: dark ? const Color(0xFF463B54) : const Color(0xFFECE6F2),
    onTertiaryContainer: dark
        ? const Color(0xFFF0EAF6)
        : const Color(0xFF463956),
    surface: dark ? const Color(0xFF0A101E) : const Color(0xFFF5F7F3),
    onSurface: dark ? const Color(0xFFF1F0EC) : const Color(0xFF1D241C),
    onSurfaceVariant: dark ? const Color(0xFFB3BDCE) : const Color(0xFF566053),
    surfaceContainerLowest: dark
        ? const Color(0xFF070C17)
        : const Color(0xFFFFFFFF),
    surfaceContainerLow: dark
        ? const Color(0xFF121B2E)
        : const Color(0xFFEDF2E8),
    surfaceContainer: dark ? const Color(0xFF18233B) : const Color(0xFFE5ECDE),
    surfaceContainerHigh: dark
        ? const Color(0xFF202D48)
        : const Color(0xFFDBE4D2),
    surfaceContainerHighest: dark
        ? const Color(0xFF293856)
        : const Color(0xFFD1DCC7),
    outline: dark ? const Color(0xFF8C99B0) : const Color(0xFF74816C),
    outlineVariant: dark ? const Color(0xFF323F5B) : const Color(0xFFC8D3BE),
  );
}

/// Component styling also works with the user's custom and dynamic colours.
ThemeData styleLittlePrinceTheme(ThemeData base) {
  final c = base.colorScheme;
  final b = base.brightness;
  final dark = b == Brightness.dark;
  final hairline = AppleSurfaceStyles.hairlineBorder(c, b);
  final cardSurface = AppleSurfaceStyles.cardFill(c, b);
  const sheetRadius = BorderRadius.vertical(top: Radius.circular(28));
  const cardRadius = BorderRadius.all(Radius.circular(20));

  return base.copyWith(
    // Instant highlight without heavy water-ripple delay.
    splashFactory: NoSplash.splashFactory,
    splashColor: c.onSurface.withValues(alpha: dark ? 0.06 : 0.04),
    highlightColor: c.onSurface.withValues(alpha: dark ? 0.08 : 0.055),
    hoverColor: c.onSurface.withValues(alpha: dark ? 0.055 : 0.04),
    focusColor: c.primary.withValues(alpha: 0.14),
    scaffoldBackgroundColor: c.surface,
    canvasColor: c.surface,
    textTheme: base.textTheme.copyWith(
      // Apple optical sizing: negative tracking & tighter leading at display
      // sizes, neutral body with airy leading, positive tracking at small sizes.
      displayLarge: base.textTheme.displayLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.9,
        height: 1.06,
      ),
      displayMedium: base.textTheme.displayMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        height: 1.08,
      ),
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.55,
        height: 1.12,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.45,
        height: 1.18,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.35,
        height: 1.22,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        height: 1.25,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.12,
        height: 1.32,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.05,
        height: 1.35,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(
        letterSpacing: 0.0,
        height: 1.48,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        letterSpacing: 0.0,
        height: 1.45,
      ),
      bodySmall: base.textTheme.bodySmall?.copyWith(
        letterSpacing: 0.1,
        height: 1.4,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.05,
      ),
      labelMedium: base.textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      ),
      labelSmall: base.textTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.w500,
        letterSpacing: 0.25,
      ),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: c.surface,
      foregroundColor: c.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        color: c.onSurface,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
      ),
    ),
    cardTheme: CardThemeData(
      color: cardSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: cardRadius,
        side: BorderSide(color: hairline, width: 0.8),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: c.secondaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: base.textTheme.labelMedium?.fontFamily,
          fontSize: 11.5,
          letterSpacing: 0.15,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? c.onSurface
              : c.onSurfaceVariant,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.surfaceContainerLow,
      indicatorColor: c.secondaryContainer,
      selectedIconTheme: IconThemeData(color: c.onSecondaryContainer),
      unselectedIconTheme: IconThemeData(color: c.onSurfaceVariant),
      selectedLabelTextStyle: TextStyle(
        fontFamily: base.textTheme.labelMedium?.fontFamily,
        fontSize: 12,
        letterSpacing: 0.1,
        color: c.onSurface,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontFamily: base.textTheme.labelMedium?.fontFamily,
        fontSize: 12,
        letterSpacing: 0.1,
        color: c.onSurfaceVariant,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.primaryContainer,
      foregroundColor: c.onPrimaryContainer,
      elevation: 0,
      hoverElevation: 0,
      focusElevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        side: BorderSide(color: hairline, width: 0.8),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        elevation: 0,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: c.primaryContainer,
        foregroundColor: c.onPrimaryContainer,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        side: BorderSide(color: hairline, width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(CircleBorder()),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return c.onSurface.withValues(alpha: dark ? 0.12 : 0.08);
          }
          if (states.contains(WidgetState.hovered)) {
            return c.onSurface.withValues(alpha: dark ? 0.08 : 0.05);
          }
          return null;
        }),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: dark
          ? c.surfaceContainerLow
          : c.surfaceContainerLowest,
      selectedColor: c.secondaryContainer,
      side: BorderSide(color: hairline, width: 0.8),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: cardSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: hairline, width: 0.9),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: hairline, width: 0.9),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.primary, width: 1.8),
      ),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          dark
              ? c.surfaceContainer.withValues(alpha: 0.95)
              : c.surfaceContainerLowest.withValues(alpha: 0.96),
        ),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(8),
        shadowColor: WidgetStatePropertyAll(
          Colors.black.withValues(alpha: dark ? 0.45 : 0.14),
        ),
        side: WidgetStatePropertyAll(BorderSide(color: hairline, width: 0.9)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark
          ? c.surfaceContainer
          : c.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: dark ? 0.54 : 0.32),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(26)),
        side: BorderSide(color: hairline, width: 0.9),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: Colors.black.withValues(alpha: dark ? 0.52 : 0.30),
      shape: const RoundedRectangleBorder(borderRadius: sheetRadius),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 6,
      backgroundColor: dark
          ? c.surfaceContainerHighest
          : const Color(0xFF202820),
      contentTextStyle: base.textTheme.bodyMedium?.copyWith(
        color: dark ? c.onSurface : Colors.white,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Colors.white.withValues(alpha: dark ? 0.10 : 0.08),
          width: 0.8,
        ),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: hairline,
      thickness: 0.8,
      space: 1,
    ),
    scrollbarTheme: ScrollbarThemeData(
      radius: const Radius.circular(999),
      thickness: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.dragged)
            ? 7
            : 4.5,
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => c.onSurface.withValues(
          alpha: states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.dragged)
              ? 0.32
              : 0.16,
        ),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 450),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF242F49) : const Color(0xFF1F261F),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
          width: 0.6,
        ),
      ),
      textStyle: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      ),
    ),
  );
}
