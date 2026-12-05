import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazumi/bean/card/bangumi_card.dart';
import 'package:kazumi/bean/widget/connected_tabs.dart';
import 'package:kazumi/bean/widget/theme_mode_toggle.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/theme/apple_design.dart';
import 'package:kazumi/theme/little_prince_banner.dart';
import 'package:kazumi/utils/theme.dart';

BangumiItem _sampleBangumi(int id, String title, double score) => BangumiItem(
  id: id,
  type: 2,
  name: title,
  nameCn: title,
  summary: '',
  airDate: '2026-10-01',
  airWeekday: 1,
  rank: id,
  images: const {},
  tags: const [],
  alias: const [],
  ratingScore: score,
  votes: 1200,
  votesCount: const [1, 2, 3, 4, 10, 20, 40, 80, 120, 60],
  info: '12 话',
);

Future<void> _maybeSavePreview(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String filename,
) async {
  const dir = String.fromEnvironment('APPLE_UI_PREVIEW_DIR');
  if (dir.isEmpty) return;
  await tester.runAsync(() async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(dir).createSync(recursive: true);
    File('$dir/$filename').writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(
      'MI_Sans_Regular',
    )..addFont(rootBundle.load('assets/fonts/MiSans-Regular.ttf'))).load();
    await (FontLoader(
      'KirakiraScript',
    )..addFont(rootBundle.load('assets/fonts/GreatVibes-Regular.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  testWidgets('AppleSpringPress forwards taps and honors reduced motion', (
    tester,
  ) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildKazumiTheme(
          brightness: Brightness.light,
          fontFamily: 'MI_Sans_Regular',
        ),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Center(
              child: AppleSpringPress(
                child: FilledButton(
                  onPressed: () => tapped++,
                  child: const Text('测试按钮'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('测试按钮'));
    await tester.pumpAndSettle();
    expect(tapped, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AppleGlassSurface adapts to OLED and high contrast', (
    tester,
  ) async {
    final oled = oledDarkTheme(
      buildKazumiTheme(
        brightness: Brightness.dark,
        fontFamily: 'MI_Sans_Regular',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: oled,
        home: MediaQuery(
          data: const MediaQueryData(highContrast: true),
          child: Scaffold(
            body: Center(
              child: AppleGlassSurface(
                weight: AppleMaterialWeight.thick,
                borderRadius: BorderRadius.circular(24),
                elevated: true,
                padding: const EdgeInsets.all(20),
                child: const Text('高对比度毛玻璃'),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('高对比度毛玻璃'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('LittlePrince Apple showcase renders cleanly in $brightness', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(1280, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final boundary = GlobalKey();
      final theme = buildKazumiTheme(
        brightness: brightness,
        fontFamily: 'MI_Sans_Regular',
      );
      final samples = [
        _sampleBangumi(1, '葬送的芙莉莲 第二季', 8.9),
        _sampleBangumi(2, '药屋少女的呢喃 第三季', 8.4),
        _sampleBangumi(3, '赛博朋克：边缘行者 2', 8.5),
        _sampleBangumi(4, '学生会也有洞！', 7.8),
        _sampleBangumi(5, '星辰旅途与小王子', 8.2),
        _sampleBangumi(6, '黎明前的流星群', 7.9),
      ];

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: RepaintBoundary(
            key: boundary,
            child: DefaultTabController(
              length: 3,
              child: Scaffold(
                backgroundColor: theme.colorScheme.surfaceContainerLow,
                body: Row(
                  children: [
                    SizedBox(
                      width: 78,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 10,
                        ),
                        child: Column(
                          children: [
                            AppleGlassSurface(
                              weight: AppleMaterialWeight.light,
                              borderRadius: BorderRadius.circular(18),
                              child: const SizedBox(
                                width: 50,
                                height: 50,
                                child: Icon(Icons.search_rounded, size: 22),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 54,
                              height: 36,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.home_rounded,
                                size: 21,
                                color: theme.colorScheme.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('推荐', style: theme.textTheme.labelSmall),
                            const SizedBox(height: 14),
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 21,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 18),
                            Icon(
                              Icons.favorite_border_rounded,
                              size: 21,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 18),
                            Icon(
                              Icons.tune_outlined,
                              size: 21,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(22),
                            bottomLeft: Radius.circular(22),
                          ),
                          border: Border(
                            left: BorderSide(
                              color: AppleSurfaceStyles.hairlineBorder(
                                theme.colorScheme,
                                brightness,
                              ),
                            ),
                          ),
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '热门番组',
                                    style: theme.textTheme.headlineMedium,
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const Spacer(),
                                  const SizedBox(
                                    width: 240,
                                    child: ConnectedTabs(
                                      labels: ['全部', '追番中', '已看'],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ThemeModeToggle(onChanged: (_) {}),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const LittlePrinceBanner(),
                              const SizedBox(height: 14),
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: samples.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 6,
                                      crossAxisSpacing: 14,
                                      mainAxisSpacing: 14,
                                      childAspectRatio: 0.56,
                                    ),
                                itemBuilder: (_, i) => BangumiCardV(
                                  bangumiItem: samples[i],
                                  enableHero: false,
                                ),
                              ),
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
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final ctx = boundary.currentContext!;
        await precacheImage(
          AssetImage(
            brightness == Brightness.dark
                ? 'assets/images/little_prince_night.jpg'
                : 'assets/images/little_prince_theme.jpg',
          ),
          ctx,
        );
      });
      await tester.pumpAndSettle();
      expect(find.text('kirakira'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _maybeSavePreview(
        tester,
        boundary,
        'apple-preview-${brightness.name}.png',
      );
    });
  }
}
