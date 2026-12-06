import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cities.dart';
import '../prayer_times.dart';
import '../shot_env.dart';

/// خلفيات التطبيق التي يختارها القارئ من الإعدادات.
enum BackgroundChoice {
  dark('داكن'),
  light('فاتح'),
  desert('صحراء'),
  sea('بحر'),
  forest('غابة'),
  night('ليل'),
  sunrise('شروق'),
  sunset('غروب');

  const BackgroundChoice(this.label);

  final String label;

  bool get isLight => this == BackgroundChoice.light;

  bool get isPhoto => asset != null;

  String? get asset {
    switch (this) {
      case BackgroundChoice.desert:
        return 'assets/backgrounds/desert.jpg';
      case BackgroundChoice.sea:
        return 'assets/backgrounds/sea.jpg';
      case BackgroundChoice.forest:
        return 'assets/backgrounds/forest.jpg';
      case BackgroundChoice.night:
        return 'assets/backgrounds/night.jpg';
      case BackgroundChoice.sunrise:
        return 'assets/backgrounds/sunrise.jpg';
      case BackgroundChoice.sunset:
        return 'assets/backgrounds/sunset.jpg';
      case BackgroundChoice.dark:
      case BackgroundChoice.light:
        return null;
    }
  }
}

/// أحجام خط الذكر.
enum FontSizeOption {
  small('صغير', 0.9),
  medium('متوسط', 1.0),
  large('كبير', 1.15),
  xlarge('كبير جدًا', 1.3);

  const FontSizeOption(this.label, this.scale);

  final String label;
  final double scale;

  static FontSizeOption forScale(double scale) {
    FontSizeOption best = FontSizeOption.medium;
    for (final FontSizeOption option in FontSizeOption.values) {
      if ((option.scale - scale).abs() < (best.scale - scale).abs()) {
        best = option;
      }
    }
    return best;
  }
}

/// إعدادات القراءة: الخلفية وحجم الخط. تُحفظ على الجهاز.
class AppSettingsController extends ChangeNotifier {
  static const String _backgroundKey = 'settings.background';
  static const String _fontScaleKey = 'settings.fontScale';
  static const String _transitionHapticKey = 'settings.transitionHaptic';
  static const String _remindersKey = 'settings.reminders';
  static const String _cityKey = 'settings.city';
  static const String _methodKey = 'settings.method';

  BackgroundChoice _background = BackgroundChoice.dark;
  double _fontScale = FontSizeOption.medium.scale;
  bool _transitionHaptic = true;
  bool _remindersEnabled = true;
  AzkarCity _city = defaultCity;
  CalcMethod? _methodOverride;

  /// معرّفات المدن كما حفظتها الإصدارات السابقة (كانت أسماء قصيرة).
  static const Map<String, String> _legacyCityIds = <String, String>{
    'suez': 'eg_suez',
    'cairo': 'eg_cairo',
    'giza': 'eg_giza',
    'alexandria': 'eg_alexandria',
    'mansoura': 'eg_mansoura',
    'asyut': 'eg_asyut',
  };

  BackgroundChoice get background => _background;
  double get fontScale => _fontScale;
  FontSizeOption get fontSize => FontSizeOption.forScale(_fontScale);

  /// اهتزاز خفيف عند الانتقال من ذكر إلى ذكر.
  bool get transitionHaptic => _transitionHaptic;

  /// تنبيه أذكار الصباح بعد الفجر وأذكار المساء بعد العصر.
  bool get remindersEnabled => _remindersEnabled;

  /// المدينة المستخدمة في حساب المواقيت.
  AzkarCity get city => _city;

  /// طريقة حساب المواقيت: ما اختاره القارئ بنفسه، أو طريقة دولته.
  CalcMethod get calcMethod => _methodOverride ?? _city.defaultMethod;

  /// هل الطريقة تتبع الدولة تلقائيًا؟
  bool get methodIsAuto => _methodOverride == null;

  Future<void> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? saved = prefs.getString(_backgroundKey);
      if (saved != null) {
        for (final BackgroundChoice option in BackgroundChoice.values) {
          if (option.name == saved) {
            _background = option;
          }
        }
      }
      _fontScale = prefs.getDouble(_fontScaleKey) ?? FontSizeOption.medium.scale;
      _transitionHaptic = prefs.getBool(_transitionHapticKey) ?? true;
      _remindersEnabled = prefs.getBool(_remindersKey) ?? true;
      final String? savedCity = prefs.getString(_cityKey);
      if (savedCity != null) {
        _city = cityById(_legacyCityIds[savedCity] ?? savedCity);
      }
      final String? methodName = prefs.getString(_methodKey);
      if (methodName != null && methodName != 'auto') {
        for (final CalcMethod option in CalcMethod.values) {
          if (option.name == methodName) {
            _methodOverride = option;
          }
        }
      }
      notifyListeners();
    } catch (_) {
      // First launch or storage unavailable: keep the defaults.
    }
  }

  Future<void> setBackground(BackgroundChoice background) async {
    if (background == _background) {
      return;
    }
    _background = background;
    notifyListeners();
    await _persist();
  }

  Future<void> setFontScale(double scale) async {
    if (scale == _fontScale) {
      return;
    }
    _fontScale = scale;
    notifyListeners();
    await _persist();
  }

  Future<void> setTransitionHaptic(bool value) async {
    if (value == _transitionHaptic) {
      return;
    }
    _transitionHaptic = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setRemindersEnabled(bool value) async {
    if (value == _remindersEnabled) {
      return;
    }
    _remindersEnabled = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setCity(AzkarCity value) async {
    if (value.id == _city.id) {
      return;
    }
    _city = value;
    notifyListeners();
    await _persist();
  }

  /// null يعني: اتبع طريقة الدولة تلقائيًا.
  Future<void> setCalcMethod(CalcMethod? value) async {
    if (value == _methodOverride) {
      return;
    }
    _methodOverride = value;
    notifyListeners();
    await _persist();
  }

  /// Screenshot pipeline only: apply a background and font size without saving.
  void previewOnly({BackgroundChoice? background, double? fontScale}) {
    if (background != null) {
      _background = background;
    }
    if (fontScale != null) {
      _fontScale = fontScale;
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_backgroundKey, _background.name);
      await prefs.setDouble(_fontScaleKey, _fontScale);
      await prefs.setBool(_transitionHapticKey, _transitionHaptic);
      await prefs.setBool(_remindersKey, _remindersEnabled);
      await prefs.setString(_cityKey, _city.id);
      await prefs.setString(_methodKey, _methodOverride?.name ?? 'auto');
    } catch (_) {
      // Nothing to do: the choice still applies for this session.
    }
  }
}

/// Screenshot pipeline only: `?bg=forest&scale=1.3` on the web build, absent in
/// normal runs and on the phone.
void applyShotSettings(AppSettingsController settings) {
  final Map<String, String> params = shotParams();
  if (params.isEmpty) {
    return;
  }
  BackgroundChoice? background;
  for (final BackgroundChoice option in BackgroundChoice.values) {
    if (option.name == params['bg']) {
      background = option;
    }
  }
  final double? scale = double.tryParse(params['scale'] ?? '');
  if (background != null || scale != null) {
    settings.previewOnly(background: background, fontScale: scale);
  }
}

class SettingsScope extends InheritedNotifier<AppSettingsController> {
  const SettingsScope({
    super.key,
    required AppSettingsController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppSettingsController of(BuildContext context) {
    final SettingsScope? scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'SettingsScope is missing above this widget');
    return scope!.notifier!;
  }
}
