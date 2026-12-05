import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/hisn.dart';
import 'screens/feed_screen.dart';
import 'screens/home_screen.dart';
import 'theme/palette.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  ));
  runApp(const AzkarApp());
}

/// Only used by the screenshot pipeline: `SHOT=morning|evening|source` in the
/// simulator's launch environment opens a screen directly. Absent in normal runs.
Widget _startScreen() {
  final String shot = Platform.environment['SHOT'] ?? '';
  switch (shot) {
    case 'morning':
      return FeedScreen(category: morningAdhkar, title: 'أذكار الصباح');
    case 'evening':
      return FeedScreen(category: eveningAdhkar, title: 'أذكار المساء');
    case 'source':
      return FeedScreen(
          category: morningAdhkar, title: 'أذكار الصباح', openSourceOnStart: true);
    default:
      return const HomeScreen();
  }
}

class AzkarApp extends StatelessWidget {
  const AzkarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'أذكار ريلز',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Amiri',
        scaffoldBackgroundColor: Palette.bgMid,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Palette.bgTop,
          brightness: Brightness.dark,
        ).copyWith(primary: Palette.gold, secondary: Palette.goldSoft),
        splashFactory: InkSparkle.splashFactory,
      ),
      builder: (BuildContext context, Widget? child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _startScreen(),
    );
  }
}
