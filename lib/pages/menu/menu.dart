import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter/services.dart';
import 'package:kazumi/bean/dialog/dialog_helper.dart';
import 'package:kazumi/bean/widget/embedded_native_control_area.dart';
import 'package:kazumi/navigation.dart';
import 'package:kazumi/pages/menu/route_visibility.dart';
import 'package:kazumi/pages/router.dart';
import 'package:kazumi/theme/apple_design.dart';

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const List<_NavDestination> _destinations = [
  _NavDestination(
    label: '推荐',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  _NavDestination(
    label: '时间表',
    icon: Icons.calendar_today_outlined,
    selectedIcon: Icons.calendar_month_rounded,
  ),
  _NavDestination(
    label: '追番',
    icon: Icons.favorite_border_rounded,
    selectedIcon: Icons.favorite_rounded,
  ),
  _NavDestination(
    label: '我的',
    icon: Icons.tune_outlined,
    selectedIcon: Icons.tune_rounded,
  ),
];

class ScaffoldMenu extends StatefulWidget {
  const ScaffoldMenu({super.key, required this.location});

  final String location;

  @override
  State<ScaffoldMenu> createState() => _ScaffoldMenu();
}

class _ScaffoldMenu extends State<ScaffoldMenu> with RouteAware {
  final _outletKey = GlobalKey<RouterOutletState>();
  late int _selectedIndex = menu.indexForPath(widget.location);
  DateTime? _lastExitPromptAt;

  /// The shell sits at the bottom of the root stack and stays mounted while
  /// other pages cover it, so it publishes that state for its subtree.
  bool _isCovered = false;

  @override
  void didUpdateWidget(covariant ScaffoldMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location != widget.location) {
      _selectedIndex = menu.indexForPath(widget.location);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<void>) {
      rootRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    rootRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPushNext() => _setCovered(true);

  @override
  void didPopNext() => _setCovered(false);

  void _setCovered(bool value) {
    if (!mounted || _isCovered == value) {
      return;
    }
    setState(() => _isCovered = value);
  }

  void _selectDestination(int index) {
    _lastExitPromptAt = null;
    if (index == _selectedIndex) {
      return;
    }
    final outlet = _outletKey.currentState;
    if (outlet == null) return;
    outlet.navigate('/tab${menu.getPath(index)}/');
    setState(() => _selectedIndex = index);
  }

  void _handleSystemBack(BuildContext context) {
    if (_outletKey.currentState?.maybePop() ?? false) {
      _lastExitPromptAt = null;
      return;
    }

    if (_selectedIndex != 0) {
      _selectDestination(0);
      return;
    }

    final now = DateTime.now();
    final lastPromptAt = _lastExitPromptAt;
    if (lastPromptAt == null ||
        now.difference(lastPromptAt) > const Duration(seconds: 2)) {
      _lastExitPromptAt = now;
      KazumiDialog.showToast(message: '再按一次退出应用', context: context);
      return;
    }

    _lastExitPromptAt = null;
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return RouteVisibility(
      isCovered: _isCovered,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _handleSystemBack(context);
          }
        },
        child: OrientationBuilder(
          builder: (context, orientation) {
            return orientation == Orientation.portrait
                ? _bottomMenu(context, _selectedIndex)
                : _sideMenu(context, _selectedIndex);
          },
        ),
      ),
    );
  }

  Widget _outlet(BuildContext context, {BorderRadius? borderRadius}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hairline = AppleSurfaceStyles.hairlineBorder(
      colors,
      theme.brightness,
      highContrast: AppleMotion.highContrast(context),
    );
    Widget child = NotificationListener<NavigationNotification>(
      // A non-poppable outlet must not override the shell's PopScope state.
      onNotification: (notification) => !notification.canHandlePop,
      child: RouterOutlet(key: _outletKey),
    );
    if (borderRadius != null) {
      child = ClipRRect(borderRadius: borderRadius, child: child);
    }
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: borderRadius,
        border: borderRadius != null
            ? Border(left: BorderSide(color: hairline, width: 0.8))
            : null,
      ),
      child: child,
    );
  }

  Widget _bottomMenu(BuildContext context, int selectedIndex) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final highContrast = AppleMotion.highContrast(context);
    final topBorder = AppleSurfaceStyles.hairlineBorder(
      colors,
      theme.brightness,
      highContrast: highContrast,
    );

    return Scaffold(
      body: _outlet(context),
      bottomNavigationBar: AppleGlassSurface(
        weight: AppleMaterialWeight.chrome,
        border: Border(
          top: BorderSide(color: topBorder, width: highContrast ? 1.2 : 0.8),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  for (var i = 0; i < _destinations.length; i++)
                    Expanded(
                      child: _GlassBottomTab(
                        destination: _destinations[i],
                        selected: i == selectedIndex,
                        onTap: () => _selectDestination(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sideMenu(BuildContext context, int selectedIndex) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const borderRadius = BorderRadius.only(
      topLeft: Radius.circular(22),
      bottomLeft: Radius.circular(22),
    );

    return Scaffold(
      backgroundColor: colors.surfaceContainerLow,
      body: Row(
        children: [
          EmbeddedNativeControlArea(
            child: _GlassSideRail(
              selectedIndex: selectedIndex,
              onSelect: _selectDestination,
              onSearch: () => context.pushNamed('/search/'),
            ),
          ),
          Expanded(child: _outlet(context, borderRadius: borderRadius)),
        ],
      ),
    );
  }
}

class _GlassSideRail extends StatelessWidget {
  const _GlassSideRail({
    required this.selectedIndex,
    required this.onSelect,
    required this.onSearch,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final highContrast = AppleMotion.highContrast(context);
    final hairline = AppleSurfaceStyles.hairlineBorder(
      colors,
      brightness,
      highContrast: highContrast,
    );

    return SizedBox(
      width: 78,
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: Column(
            children: [
              // Floating tactile search pill at top (preserving no logo/name spec).
              Tooltip(
                message: '搜索',
                child: AppleSpringPress(
                  pressedScale: 0.92,
                  hoverScale: 1.04,
                  child: Material(
                    color: brightness == Brightness.dark
                        ? colors.surfaceContainerHigh.withValues(alpha: 0.85)
                        : colors.surfaceContainerLowest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: hairline, width: 0.9),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onSearch,
                      child: SizedBox(
                        width: 50,
                        height: 50,
                        child: Icon(
                          Icons.search_rounded,
                          size: 22,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              for (var i = 0; i < _destinations.length; i++) ...[
                if (i > 0) const SizedBox(height: 6),
                _GlassRailItem(
                  destination: _destinations[i],
                  selected: i == selectedIndex,
                  onTap: () => onSelect(i),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassRailItem extends StatelessWidget {
  const _GlassRailItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final reduceMotion = AppleMotion.reduceMotion(context);
    final duration = reduceMotion ? Duration.zero : AppleMotion.standardFade;
    final hairline = AppleSurfaceStyles.hairlineBorder(
      colors,
      theme.brightness,
      highContrast: AppleMotion.highContrast(context),
    );

    final activeFill = dark
        ? colors.secondaryContainer.withValues(alpha: 0.92)
        : colors.secondaryContainer;
    final iconColor = selected
        ? colors.onSecondaryContainer
        : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: destination.label,
      child: Tooltip(
        message: destination.label,
        child: AppleSpringPress(
          pressedScale: 0.93,
          hoverScale: 1.03,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    width: 54,
                    height: 36,
                    decoration: BoxDecoration(
                      color: selected ? activeFill : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      border: selected
                          ? Border.all(
                              color: dark
                                  ? Colors.white.withValues(alpha: 0.12)
                                  : hairline,
                              width: 0.8,
                            )
                          : null,
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: dark ? 0.28 : 0.06,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(
                      selected ? destination.selectedIcon : destination.icon,
                      size: 21,
                      color: iconColor,
                    ),
                  ),
                  AnimatedSize(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    child: selected
                        ? Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              destination.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w600,
                                fontSize: 11.5,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassBottomTab extends StatelessWidget {
  const _GlassBottomTab({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final reduceMotion = AppleMotion.reduceMotion(context);
    final duration = reduceMotion ? Duration.zero : AppleMotion.quickFade;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: destination.label,
      child: AppleSpringPress(
        pressedScale: 0.94,
        enableHover: false,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: selected
                  ? (dark
                        ? colors.secondaryContainer.withValues(alpha: 0.82)
                        : colors.secondaryContainer.withValues(alpha: 0.92))
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              border: selected
                  ? Border.all(
                      color: dark
                          ? Colors.white.withValues(alpha: 0.12)
                          : colors.onSurface.withValues(alpha: 0.06),
                      width: 0.7,
                    )
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  size: 21,
                  color: selected
                      ? colors.onSecondaryContainer
                      : colors.onSurfaceVariant,
                ),
                const SizedBox(height: 2),
                Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? colors.onSecondaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
