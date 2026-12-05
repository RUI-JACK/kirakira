import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:kazumi/bean/card/network_img_layer.dart';
import 'package:kazumi/bean/dialog/dialog_helper.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/theme/apple_design.dart';

// 视频卡片 - Apple TV 风格海报卡片
class BangumiCardV extends StatefulWidget {
  const BangumiCardV({
    super.key,
    required this.bangumiItem,
    this.canTap = true,
    this.enableHero = true,
  });

  final BangumiItem bangumiItem;
  final bool canTap;
  final bool enableHero;

  @override
  State<BangumiCardV> createState() => _BangumiCardVState();
}

class _BangumiCardVState extends State<BangumiCardV> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final highContrast = AppleMotion.highContrast(context);
    final reduceMotion = AppleMotion.reduceMotion(context);
    final borderColor = AppleSurfaceStyles.hairlineBorder(
      colors,
      brightness,
      highContrast: highContrast,
    );
    const radius = BorderRadius.all(Radius.circular(18));

    return AppleSpringPress(
      pressedScale: 0.968,
      hoverScale: 1.018,
      onHoverChanged: (value) {
        if (mounted) setState(() => _hovered = value);
      },
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : AppleMotion.quickFade,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: AppleSurfaceStyles.cardFill(colors, brightness),
          borderRadius: radius,
          border: Border.all(
            color: _hovered
                ? colors.primary.withValues(alpha: 0.28)
                : borderColor,
            width: highContrast ? 1.1 : 0.8,
          ),
          boxShadow: AppleSurfaceStyles.cardShadow(
            brightness,
            hovered: _hovered,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              if (!widget.canTap) {
                KazumiDialog.showToast(message: '编辑模式');
                return;
              }
              context.pushNamed('/info/', arguments: widget.bangumiItem);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 0.65,
                  child: LayoutBuilder(
                    builder: (context, boxConstraints) {
                      final double maxWidth = boxConstraints.maxWidth;
                      final double maxHeight = boxConstraints.maxHeight;
                      final image = NetworkImgLayer(
                        src: widget.bangumiItem.images['large'] ?? '',
                        width: maxWidth,
                        height: maxHeight,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(17),
                        ),
                      );
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          widget.enableHero
                              ? Hero(
                                  transitionOnUserGestures: true,
                                  flightShuttleBuilder:
                                      NetworkImgLayer.heroFlightShuttleBuilder,
                                  tag: widget.bangumiItem.id,
                                  child: image,
                                )
                              : image,
                          // Subtle bottom rim keeps bright covers cleanly
                          // separated from the title plate.
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 1,
                            child: ColoredBox(
                              color: AppleSurfaceStyles.posterRim(brightness),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                BangumiContent(bangumiItem: widget.bangumiItem),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BangumiContent extends StatelessWidget {
  const BangumiContent({super.key, required this.bangumiItem});

  final BangumiItem bangumiItem;

  @override
  Widget build(BuildContext context) {
    final ts = MediaQuery.textScalerOf(context);
    final theme = Theme.of(context);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 7, 9, 6),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final style = (theme.textTheme.bodyMedium ?? DefaultTextStyle.of(context).style)
                .copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.05,
                  height: 1.32,
                  color: theme.colorScheme.onSurface,
                );
            final textScaler = ts.clamp(maxScaleFactor: 1.1);
            final painter = TextPainter(
              text: TextSpan(text: bangumiItem.nameCn, style: style),
              textDirection: Directionality.of(context),
              textScaler: textScaler,
            );
            final lines = (constraints.maxHeight / painter.preferredLineHeight)
                .floor()
                .clamp(1, 3);
            painter.dispose();
            return Text(
              bangumiItem.nameCn,
              textAlign: TextAlign.start,
              style: style,
              textScaler: textScaler,
              maxLines: lines,
              overflow: TextOverflow.ellipsis,
            );
          },
        ),
      ),
    );
  }
}
