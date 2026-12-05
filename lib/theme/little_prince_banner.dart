import 'package:flutter/material.dart';
import 'package:kazumi/theme/apple_design.dart';
import 'package:kazumi/theme/little_prince_theme.dart';

/// User-supplied illustration framed as an Apple editorial showcase hero card
/// without cropping its character.
class LittlePrinceBanner extends StatefulWidget {
  const LittlePrinceBanner({super.key});

  @override
  State<LittlePrinceBanner> createState() => _LittlePrinceBannerState();
}

class _LittlePrinceBannerState extends State<LittlePrinceBanner> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final highContrast = AppleMotion.highContrast(context);
    final reduceMotion = AppleMotion.reduceMotion(context);
    final paper = dark ? const Color(0xFF0B1329) : const Color(0xFFF3F8F3);
    final outerSurface = dark
        ? (colors.surface == Colors.black
              ? const Color(0xFF101624)
              : const Color(0xFF141E34))
        : Colors.white;
    final outerBorder = dark
        ? Colors.white.withValues(alpha: highContrast ? 0.32 : 0.11)
        : colors.onSurface.withValues(alpha: highContrast ? 0.30 : 0.085);
    final innerRim = dark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.045);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
        final artwork = LayoutBuilder(
          builder: (context, pictureConstraints) {
            final ratio =
                pictureConstraints.maxWidth / pictureConstraints.maxHeight;
            // At ordinary desktop widths, crop only the lower planet.
            // Very wide frames keep the entire illustration instead.
            return Image.asset(
              dark ? littlePrinceDarkArtwork : littlePrinceArtwork,
              fit: ratio > 1.71 && ratio <= 3.1 ? BoxFit.cover : BoxFit.contain,
              alignment: Alignment.topRight,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.expand(),
            );
          },
        );
        final captionPill = Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: dark
                ? Colors.white.withValues(alpha: 0.065)
                : colors.surfaceContainerLowest.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: dark
                  ? Colors.white.withValues(alpha: 0.10)
                  : colors.onSurface.withValues(alpha: 0.07),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                  boxShadow: dark
                      ? [
                          BoxShadow(
                            color: colors.primary.withValues(alpha: 0.65),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'The Little Prince · Stars & Beyond',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontFamily: 'KirakiraScript',
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                    height: 1.25,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        );

        return Semantics(
          label: '小王子主题插画：小王子站在小行星上，周围是黄色星星。图片由用户提供。',
          child: MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: AnimatedContainer(
              duration: reduceMotion ? Duration.zero : AppleMotion.standardFade,
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: outerSurface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: outerBorder, width: 0.9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: dark
                          ? (_hovered ? 0.36 : 0.26)
                          : (_hovered ? 0.08 : 0.05),
                    ),
                    blurRadius: _hovered ? 28 : 20,
                    offset: Offset(0, _hovered ? 10 : 6),
                  ),
                  if (dark)
                    BoxShadow(
                      color: colors.primary.withValues(
                        alpha: _hovered ? 0.08 : 0.04,
                      ),
                      blurRadius: 32,
                      spreadRadius: -4,
                    ),
                ],
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: paper,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: innerRim, width: 0.7),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: compact || largeText
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AspectRatio(
                              aspectRatio: dark ? 2674 / 1568 : 800 / 469,
                              child: ShaderMask(
                                blendMode: BlendMode.dstIn,
                                shaderCallback: (bounds) =>
                                    const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white,
                                        Colors.white,
                                        Colors.transparent,
                                      ],
                                      stops: [0, 0.78, 1],
                                    ).createShader(bounds),
                                child: artwork,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                10,
                                18,
                                16,
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 14,
                                runSpacing: 8,
                                children: [
                                  Text(
                                    'kirakira',
                                    semanticsLabel: 'キラキラ',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: colors.primary,
                                      fontFamily: 'KirakiraScript',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 36,
                                      height: 1.15,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                  captionPill,
                                ],
                              ),
                            ),
                          ],
                        )
                      : SizedBox(
                          height: 274,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Soft ambient glow behind the brand script.
                              Positioned(
                                left: -40,
                                top: -40,
                                width: 320,
                                height: 260,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: RadialGradient(
                                        colors: [
                                          colors.primary.withValues(
                                            alpha: dark ? 0.10 : 0.04,
                                          ),
                                          colors.primary.withValues(alpha: 0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: SizedBox(
                                  width: (constraints.maxWidth * 0.68).clamp(
                                    0.0,
                                    840.0,
                                  ),
                                  height: 274,
                                  child: ShaderMask(
                                    // Fade the image seamlessly into one shared canvas.
                                    blendMode: BlendMode.dstIn,
                                    shaderCallback: (bounds) =>
                                        const LinearGradient(
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                          colors: [
                                            Colors.transparent,
                                            Colors.white,
                                            Colors.white,
                                          ],
                                          stops: [0, 0.32, 1],
                                        ).createShader(bounds),
                                    child: artwork,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  32,
                                  26,
                                  28,
                                  24,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: SizedBox(
                                    width: constraints.maxWidth * 0.44,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'kirakira',
                                          semanticsLabel: 'キラキラ',
                                          style: theme.textTheme.headlineMedium
                                              ?.copyWith(
                                                color: colors.primary,
                                                fontFamily: 'KirakiraScript',
                                                fontWeight: FontWeight.w400,
                                                fontSize: 54,
                                                height: 1.12,
                                                letterSpacing: 0,
                                              ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'Keep your favorite stories among the stars.',
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                                color: colors.onSurface
                                                    .withValues(alpha: 0.88),
                                                fontFamily: 'KirakiraScript',
                                                fontWeight: FontWeight.w400,
                                                fontSize: 24,
                                                height: 1.35,
                                                letterSpacing: 0,
                                              ),
                                        ),
                                        const Spacer(),
                                        captionPill,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
