import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/hisn.dart';
import 'screens/feed_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'settings/app_settings.dart';
import 'shot_env.dart';
import 'theme/azkar_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  final AppSettingsController settings = AppSettingsController();
  await settings.load();
  applyShotSettings(settings);
  runApp(AzkarApp(settings: settings));
}

/// Only used by the screenshot pipeline: `SHOT=morning|evening|source|settings`
/// in the simulator's launch environment, or `?shot=` on the web build, opens a
/// screen directly. Absent in normal runs.
Widget _startScreen() {
  final String shot = shotEnv();
  switch (shot) {
    case 'morning':
      return FeedScreen(category: morningAdhkar, title: 'أذكار الصباح');
    case 'evening':
      return FeedScreen(category: eveningAdhkar, title: 'أذكار المساء');
    case 'source':
      return FeedScreen(
          category: morningAdhkar, title: 'أذكار الصباح', openSourceOnStart: true);
    case 'settings':
      return const SettingsScreen();
    default:
      return const HomeScreen();
  }
}

class AzkarApp extends StatefulWidget {
  const AzkarApp({super.key, this.settings});

  final AppSettingsController? settings;

  @override
  State<AzkarApp> createState() => _AzkarAppState();
}

class _AzkarAppState extends State<AzkarApp> {
  late final AppSettingsController _settings = widget.settings ?? AppSettingsController();

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      controller: _settings,
      child: AnimatedBuilder(
        animation: _settings,
        builder: (BuildContext context, Widget? _) {
          return MaterialApp(
            title: 'أذكار ريلز',
            debugShowCheckedModeBanner: false,
            theme: azkarTheme(_settings.background),
            builder: (BuildContext context, Widget? child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(_settings.fontScale),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: _startScreen(),
          );
        },
      ),
    );
  }
}
