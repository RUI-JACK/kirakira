import 'package:flutter/material.dart';
import 'package:kazumi/theme/apple_design.dart';

const double _connectedGroupHeight = 42;
const double _connectedGroupGap = 4;

class ConnectedTabs extends StatelessWidget {
  const ConnectedTabs({
    super.key,
    required this.labels,
    this.controller,
    this.padding = EdgeInsets.zero,
  });

  final List<String> labels;
  final TabController? controller;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final tabController = controller ?? DefaultTabController.of(context);
    assert(labels.isNotEmpty && labels.length == tabController.length);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;

    return Padding(
      padding: padding,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: brightness == Brightness.dark
              ? colors.surfaceContainerLow
              : colors.surfaceContainerLow.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppleSurfaceStyles.hairlineBorder(
              colors,
              brightness,
              highContrast: AppleMotion.highContrast(context),
            ),
            width: 0.8,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: SizedBox(
            height: _connectedGroupHeight - 6,
            child: AnimatedBuilder(
              animation: tabController.animation!,
              builder: (context, _) {
                final position = tabController.animation!.value;
                return Row(
                  children: [
                    for (var index = 0; index < labels.length; index++) ...[
                      if (index != 0) const SizedBox(width: _connectedGroupGap),
                      Expanded(
                        child: _ConnectedSegment(
                          label: labels[index],
                          selection: (1 - (position - index).abs()).clamp(
                            0.0,
                            1.0,
                          ),
                          onTap: () => tabController.animateTo(index),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ConnectedSegment extends StatelessWidget {
  const _ConnectedSegment({
    required this.label,
    required this.selection,
    required this.onTap,
  });

  final String label;
  final double selection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final activeBg = dark
        ? colorScheme.secondaryContainer
        : colorScheme.surfaceContainerLowest;
    final activeFg = dark
        ? colorScheme.onSecondaryContainer
        : colorScheme.onSurface;

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selection > 0.5,
      child: AppleSpringPress(
        pressedScale: 0.96,
        enableHover: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color.lerp(Colors.transparent, activeBg, selection),
            borderRadius: BorderRadius.circular(11),
            boxShadow: selection > 0.25
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: (dark ? 0.24 : 0.065) * selection,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(11),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: selection > 0.5
                        ? FontWeight.w600
                        : FontWeight.w500,
                    color: Color.lerp(
                      colorScheme.onSurfaceVariant,
                      activeFg,
                      selection,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
