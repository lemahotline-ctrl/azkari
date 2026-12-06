import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/hisn.dart';
import 'reminders.dart';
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
  try {
    await Reminders.ensureInitialized();
  } catch (_) {
    // التنبيهات غير متاحة على هذا الجهاز: يفتح التطبيق عاديًا.
  }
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
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    Reminders.onOpen = (String target) {
      final NavigatorState? navigator = _navigatorKey.currentState;
      if (navigator == null) {
        return;
      }
      navigator.push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => target == 'evening'
              ? FeedScreen(category: eveningAdhkar, title: 'أذكار المساء')
              : FeedScreen(category: morningAdhkar, title: 'أذكار الصباح'),
        ),
      );
    };
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncReminders());
  }

  /// يطلب إذن التنبيهات أول فتح، ثم يجدّد جدول الشهر القادم.
  Future<void> _syncReminders() async {
    final bool granted = await Reminders.requestPermission();
    if (!granted) {
      if (_settings.remindersEnabled) {
        await _settings.setRemindersEnabled(false);
      }
      return;
    }
    await Reminders.reschedule(
      enabled: _settings.remindersEnabled,
      city: _settings.city,
      method: _settings.calcMethod,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      controller: _settings,
      child: AnimatedBuilder(
        animation: _settings,
        builder: (BuildContext context, Widget? _) {
          return MaterialApp(
            navigatorKey: _navigatorKey,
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
