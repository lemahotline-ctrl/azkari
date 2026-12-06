// Screenshot pipeline: renders the app offscreen at iPhone size so the look can
// be reviewed without a device. Run with:
//   flutter test shots/screenshots_test.dart --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/data/hisn.dart';
import 'package:azkari/screens/feed_screen.dart';
import 'package:azkari/screens/home_screen.dart';
import 'package:azkari/screens/settings_screen.dart';
import 'package:azkari/settings/app_settings.dart';
import 'package:azkari/theme/azkar_theme.dart';

Future<void> _loadFonts() async {
  for (final String file in <String>['Naskh-Regular.ttf', 'Naskh-Bold.ttf']) {
    final FontLoader loader = FontLoader('Naskh');
    final File f = File('assets/fonts/$file');
    loader.addFont(Future<ByteData>.value(
      ByteData.sublistView(f.readAsBytesSync()),
    ));
    await loader.load();
  }
  // Material icons, so the gear/back/refresh glyphs render instead of boxes.
  final File icons = File(
      '/home/sandbox/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final FontLoader loader = FontLoader('MaterialIcons');
    loader.addFont(Future<ByteData>.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

Widget _app({
  required BackgroundChoice background,
  required double scale,
  required Widget home,
}) {
  final AppSettingsController settings = AppSettingsController();
  settings.previewOnly(background: background, fontScale: scale);
  return SettingsScope(
    controller: settings,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: azkarTheme(background),
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(textDirection: TextDirection.rtl, child: child!),
      ),
      home: home,
    ),
  );
}

Future<void> _shot(
  WidgetTester tester, {
  required String name,
  required BackgroundChoice background,
  required Widget home,
  double scale = 1.0,
}) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(780, 1688);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(_app(background: background, scale: scale, home: home));
  await tester.pumpAndSettle();
  // Photo backgrounds decode asynchronously; wait for every one of them so the
  // settings tiles and the screen background are painted before capturing.
  await tester.runAsync(() async {
    for (final BackgroundChoice option in BackgroundChoice.values) {
      if (option.asset != null) {
        await precacheImage(
            AssetImage(option.asset!), tester.element(find.byType(MaterialApp)));
      }
    }
  });
  await tester.pumpAndSettle();
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('settings dark', (WidgetTester t) async {
    await _shot(t, name: '01-settings-dark', background: BackgroundChoice.dark, home: const SettingsScreen());
  });

  testWidgets('settings desert', (WidgetTester t) async {
    await _shot(t, name: '02-settings-desert', background: BackgroundChoice.desert, home: const SettingsScreen());
  });

  testWidgets('settings light', (WidgetTester t) async {
    await _shot(t, name: '03-settings-light', background: BackgroundChoice.light, home: const SettingsScreen());
  });

  testWidgets('settings large font', (WidgetTester t) async {
    await _shot(t,
        name: '04-settings-large-font',
        background: BackgroundChoice.light,
        scale: FontSizeOption.xlarge.scale,
        home: const SettingsScreen());
  });

  for (final BackgroundChoice bg in BackgroundChoice.values) {
    testWidgets('home ${bg.name}', (WidgetTester t) async {
      await _shot(t, name: '10-home-${bg.name}', background: bg, home: const HomeScreen());
    });
  }

  testWidgets('feed dark small', (WidgetTester t) async {
    await _shot(t,
        name: '20-feed-dark-small',
        background: BackgroundChoice.dark,
        scale: FontSizeOption.small.scale,
        home: FeedScreen(category: morningAdhkar, title: 'أذكار الصباح'));
  });

  testWidgets('feed dark large', (WidgetTester t) async {
    await _shot(t,
        name: '21-feed-dark-large',
        background: BackgroundChoice.dark,
        scale: FontSizeOption.xlarge.scale,
        home: FeedScreen(category: morningAdhkar, title: 'أذكار الصباح'));
  });

  testWidgets('feed light large', (WidgetTester t) async {
    await _shot(t,
        name: '22-feed-light-large',
        background: BackgroundChoice.light,
        scale: FontSizeOption.xlarge.scale,
        home: FeedScreen(category: morningAdhkar, title: 'أذكار الصباح'));
  });

  testWidgets('feed desert large', (WidgetTester t) async {
    await _shot(t,
        name: '23-feed-desert-large',
        background: BackgroundChoice.desert,
        scale: FontSizeOption.xlarge.scale,
        home: FeedScreen(category: morningAdhkar, title: 'أذكار الصباح'));
  });

  testWidgets('feed forest large', (WidgetTester t) async {
    await _shot(t,
        name: '24-feed-forest-large',
        background: BackgroundChoice.forest,
        scale: FontSizeOption.xlarge.scale,
        home: FeedScreen(category: morningAdhkar, title: 'أذكار الصباح'));
  });

  testWidgets('feed sea small', (WidgetTester t) async {
    await _shot(t,
        name: '25-feed-sea-small',
        background: BackgroundChoice.sea,
        scale: FontSizeOption.small.scale,
        home: FeedScreen(category: morningAdhkar, title: 'أذكار الصباح'));
  });
}
