import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:kazumi/bean/widget/bangumi_mirror_error_widget.dart';
import 'package:kazumi/bean/widget/kazumi_menu.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/pages/popular/popular_controller.dart';
import 'package:kazumi/bean/card/bangumi_card.dart';
import 'package:kazumi/theme/apple_design.dart';
import 'package:kazumi/utils/constants.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:window_manager/window_manager.dart';
import 'package:kazumi/services/logging/logger.dart';
import 'package:kazumi/services/platform/desktop_window_config.dart';
import 'package:kazumi/bean/appbar/drag_to_move_bar.dart' as dtb;
import 'package:kazumi/utils/device.dart';
import 'package:kazumi/theme/little_prince_banner.dart';
import 'package:kazumi/bean/settings/theme_provider.dart';
import 'package:kazumi/bean/widget/theme_mode_toggle.dart';
import 'package:kazumi/services/storage/storage.dart';

class PopularPage extends StatefulWidget {
  const PopularPage({super.key, required this.controller});

  final PopularController controller;

  @override
  State<PopularPage> createState() => _PopularPageState();
}

class _PopularPageState extends State<PopularPage> {
  late final ScrollController scrollController;
  PopularController get popularController => widget.controller;
  bool _showBackToTop = false;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController(
      initialScrollOffset: popularController.scrollOffset,
    );
    _showBackToTop = popularController.scrollOffset > 220;
    scrollController.addListener(scrollListener);
    if (popularController.trendList.isEmpty) {
      popularController.queryBangumiByTrend();
    }
  }

  @override
  void dispose() {
    scrollController.removeListener(scrollListener);
    scrollController.dispose();
    super.dispose();
  }

  void scrollListener() {
    final offset = scrollController.offset;
    popularController.scrollOffset = offset;
    final shouldShow = offset > 220;
    if (shouldShow != _showBackToTop && mounted) {
      setState(() => _showBackToTop = shouldShow);
    }
    if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 200 &&
        !popularController.isLoadingMore) {
      KazumiLogger().i(
        'PopularPageController: Fetching next recommendation batch',
      );
      if (popularController.currentTag != '') {
        popularController.queryBangumiByTag();
      } else {
        popularController.queryBangumiByTrend();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final reduceMotion = AppleMotion.reduceMotion(context);

    return Scaffold(
      body: CustomScrollView(
        controller: scrollController,
        slivers: [
          buildSliverAppBar(),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(18, 2, 18, 18),
              child: LittlePrinceBanner(),
            ),
          ),
          SliverToBoxAdapter(
            child: Observer(
              builder: (_) => AnimatedOpacity(
                opacity: popularController.isLoadingMore ? 1.0 : 0.0,
                duration: reduceMotion
                    ? Duration.zero
                    : AppleMotion.standardFade,
                child: popularController.isLoadingMore
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: const LinearProgressIndicator(minHeight: 3),
                        ),
                      )
                    : const SizedBox(height: 3),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            sliver: Observer(
              builder: (_) {
                if (popularController.isTimeOut) {
                  return SliverToBoxAdapter(
                    child: SizedBox(
                      height: 400,
                      child: BangumiMirrorErrorWidget(
                        onRetry: () {
                          if (popularController.trendList.isEmpty) {
                            popularController.queryBangumiByTrend();
                          } else {
                            popularController.queryBangumiByTag();
                          }
                        },
                        onSettingsReturned: () {
                          if (mounted) {
                            setState(() {});
                          }
                        },
                      ),
                    ),
                  );
                }
                return contentGrid(
                  (popularController.currentTag == '')
                      ? popularController.trendList
                      : popularController.bangumiList,
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: IgnorePointer(
        ignoring: !_showBackToTop,
        child: AnimatedOpacity(
          opacity: _showBackToTop ? 1.0 : 0.0,
          duration: reduceMotion ? Duration.zero : AppleMotion.standardFade,
          curve: Curves.easeOutCubic,
          child: AnimatedScale(
            scale: _showBackToTop || reduceMotion ? 1.0 : 0.84,
            duration: reduceMotion ? Duration.zero : AppleMotion.standardFade,
            curve: Curves.easeOutCubic,
            child: Tooltip(
              message: '回到顶部',
              child: AppleSpringPress(
                pressedScale: 0.92,
                hoverScale: 1.05,
                child: AppleGlassSurface(
                  weight: AppleMaterialWeight.light,
                  borderRadius: BorderRadius.circular(20),
                  elevated: true,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => scrollController.animateTo(
                        0,
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 380),
                        curve: Curves.easeOutCubic,
                      ),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons.arrow_upward_rounded,
                          size: 21,
                          color: colors.onSurface,
                        ),
                      ),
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

  Widget contentGrid(List<BangumiItem> bangumiList) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    int crossCount = 3;
    if (screenWidth > LayoutBreakpoint.compact['width']!) {
      crossCount = 5;
    }
    if (screenWidth > LayoutBreakpoint.medium['width']!) {
      crossCount = 6;
    }
    final spacing = screenWidth > LayoutBreakpoint.compact['width']!
        ? 14.0
        : 10.0;
    return SliverPadding(
      padding: const EdgeInsets.all(6),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          crossAxisCount: crossCount,
          mainAxisExtent:
              screenWidth / crossCount / 0.65 +
              MediaQuery.textScalerOf(context).scale(38.0),
        ),
        delegate: SliverChildBuilderDelegate((BuildContext context, int index) {
          return bangumiList.isNotEmpty
              ? BangumiCardV(bangumiItem: bangumiList[index])
              : null;
        }, childCount: bangumiList.isNotEmpty ? bangumiList.length : 10),
      ),
    );
  }

  Widget buildSliverAppBar() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final actions = buildActions();
    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: 112,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 0,
      centerTitle: false,
      backgroundColor: Colors.transparent,
      actions: actions,
      title: null,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final topPad = MediaQuery.of(context).padding.top;
          final double maxExtent = 112 - topPad;
          final t =
              (1 -
              ((constraints.maxHeight - kToolbarHeight - topPad) /
                      (maxExtent - kToolbarHeight))
                  .clamp(0.0, 1.0));
          final fontWeight = t < 0.5 ? FontWeight.w700 : FontWeight.w600;
          final fontSize = lerpDouble(28, 20, t)!;
          final showGlass = t > 0.08;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Translucent frosted glass chrome materializes smoothly on scroll.
              Positioned.fill(
                child: showGlass
                    ? AppleGlassSurface(
                        weight: AppleMaterialWeight.regular,
                        tint: colors.surface.withValues(
                          alpha: lerpDouble(0.0, dark ? 0.82 : 0.84, t)!,
                        ),
                        border: Border(
                          bottom: BorderSide(
                            color: AppleSurfaceStyles.hairlineBorder(
                              colors,
                              theme.brightness,
                              highContrast: AppleMotion.highContrast(context),
                            ).withValues(alpha: t * 0.9),
                            width: 0.7,
                          ),
                        ),
                        child: const SizedBox.expand(),
                      )
                    : ColoredBox(color: colors.surface),
              ),
              SafeArea(
                bottom: false,
                child: dtb.DragToMoveArea(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 18,
                        top: 6,
                        bottom: 6,
                        right: actions.length * 48.0 + 16,
                      ),
                      child: SizedBox(
                        height: 44,
                        child: Observer(
                          builder: (_) {
                            final bool isTrend =
                                popularController.currentTag == '';
                            return KazumiMenuButton(
                              animated: true,
                              style: const MenuStyle(
                                maximumSize: WidgetStatePropertyAll(
                                  Size(240, 360),
                                ),
                              ),
                              menuChildren: [
                                for (final tag in ['', ...defaultAnimeTags])
                                  KazumiMenuItem(
                                    label: tag.isEmpty ? '热门番组' : tag,
                                    selected:
                                        tag == popularController.currentTag,
                                    onPressed: () => _selectTag(tag),
                                  ),
                              ],
                              builder: (context, toggle) => AppleSpringPress(
                                pressedScale: 0.96,
                                hoverScale: 1.015,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: toggle,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            isTrend
                                                ? '热门番组'
                                                : popularController.currentTag,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                  fontWeight: fontWeight,
                                                  fontSize: fontSize,
                                                  letterSpacing: lerpDouble(
                                                    -0.5,
                                                    -0.25,
                                                    t,
                                                  ),
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: colors.surfaceContainerHigh
                                                .withValues(alpha: 0.7),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 18,
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> buildActions() {
    return <Widget>[
      if (MediaQuery.of(context).orientation == Orientation.portrait)
        IconButton(
          tooltip: '搜索',
          onPressed: () => context.pushNamed('/search/'),
          icon: const Icon(Icons.search_rounded, size: 22),
        ),
      IconButton(
        tooltip: '历史记录',
        onPressed: () => context.pushNamed('/settings/history/'),
        icon: const Icon(Icons.history_rounded, size: 22),
      ),
      ThemeModeToggle(
        onChanged: (mode) async {
          context.read<ThemeProvider>().setThemeMode(mode);
          await GStorage.putSetting(
            SettingsKeys.themeMode,
            mode == ThemeMode.dark ? 'dark' : 'light',
          );
        },
      ),
      if (isDesktop() && !DesktopWindowConfig.showWindowButton)
        IconButton(
          tooltip: '退出',
          onPressed: () => windowManager.close(),
          icon: const Icon(Icons.close_rounded, size: 21),
        ),
      const SizedBox(width: 6),
    ];
  }

  Future<void> _selectTag(String selected) async {
    if (!mounted || selected == popularController.currentTag) return;
    scrollController.animateTo(
      0,
      duration: AppleMotion.reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
    popularController.setCurrentTag(selected);
    if (selected.isEmpty) {
      popularController.clearBangumiList();
      if (popularController.trendList.isEmpty) {
        await popularController.queryBangumiByTrend();
      }
    } else {
      await popularController.queryBangumiByTag(type: 'init');
    }
  }
}
