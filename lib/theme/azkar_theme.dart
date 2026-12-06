import 'package:flutter/material.dart';

import '../settings/app_settings.dart';
import 'palette.dart';

/// ألوان الشاشة تتبع الخلفية المختارة: النص والبطاقات والذهب تتغير معها
/// حتى يبقى الذكر مقروءًا على كل خلفية.
@immutable
class AzkarColors extends ThemeExtension<AzkarColors> {
  const AzkarColors({
    required this.background,
    required this.backgroundColors,
    required this.scrim,
    required this.text,
    required this.muted,
    required this.gold,
    required this.goldSoft,
    required this.card,
    required this.cardBorder,
    required this.isLight,
  });

  final BackgroundChoice background;
  final List<Color> backgroundColors;
  final List<Color> scrim;
  final Color text;
  final Color muted;
  final Color gold;
  final Color goldSoft;
  final Color card;
  final Color cardBorder;
  final bool isLight;

  String? get asset => background.asset;

  static AzkarColors of(BuildContext context) =>
      Theme.of(context).extension<AzkarColors>() ?? forBackground(BackgroundChoice.dark);

  static AzkarColors forBackground(BackgroundChoice background) {
    switch (background) {
      case BackgroundChoice.dark:
        return const AzkarColors(
          background: BackgroundChoice.dark,
          backgroundColors: <Color>[Palette.bgTop, Palette.bgMid, Palette.bgBottom],
          scrim: <Color>[Color(0x00000000), Color(0x00000000), Color(0x00000000)],
          text: Palette.text,
          muted: Palette.muted,
          gold: Palette.gold,
          goldSoft: Palette.goldSoft,
          card: Color(0xF210312B),
          cardBorder: Color(0x38E3C489),
          isLight: false,
        );
      case BackgroundChoice.light:
        return const AzkarColors(
          background: BackgroundChoice.light,
          backgroundColors: <Color>[Color(0xFFFCF8EF), Color(0xFFF4ECDA), Color(0xFFE8DCC3)],
          scrim: <Color>[Color(0x00000000), Color(0x00000000), Color(0x00000000)],
          text: Color(0xFF1B2A25),
          muted: Color(0xFF5F7169),
          gold: Color(0xFF8B6A2E),
          goldSoft: Color(0xFFA98A4E),
          card: Color(0xFFFFFFFF),
          cardBorder: Color(0x598B6A2E),
          isLight: true,
        );
      case BackgroundChoice.desert:
      case BackgroundChoice.sea:
      case BackgroundChoice.forest:
      case BackgroundChoice.night:
      case BackgroundChoice.sunrise:
      case BackgroundChoice.sunset:
        return AzkarColors(
          background: background,
          backgroundColors: const <Color>[Color(0xFF07110F), Color(0xFF07110F), Color(0xFF07110F)],
          scrim: const <Color>[Color(0x9905110F), Color(0x8C05110F), Color(0xB805110F)],
          text: const Color(0xFFFBF7ED),
          muted: const Color(0xFFD8E3DD),
          gold: const Color(0xFFF0D7A2),
          goldSoft: const Color(0xFFCBB07C),
          card: const Color(0xB80B1B18),
          cardBorder: const Color(0x52F0D7A2),
          isLight: false,
        );
    }
  }

  @override
  AzkarColors copyWith({
    BackgroundChoice? background,
    List<Color>? backgroundColors,
    List<Color>? scrim,
    Color? text,
    Color? muted,
    Color? gold,
    Color? goldSoft,
    Color? card,
    Color? cardBorder,
    bool? isLight,
  }) {
    return AzkarColors(
      background: background ?? this.background,
      backgroundColors: backgroundColors ?? this.backgroundColors,
      scrim: scrim ?? this.scrim,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      gold: gold ?? this.gold,
      goldSoft: goldSoft ?? this.goldSoft,
      card: card ?? this.card,
      cardBorder: cardBorder ?? this.cardBorder,
      isLight: isLight ?? this.isLight,
    );
  }

  @override
  AzkarColors lerp(ThemeExtension<AzkarColors>? other, double t) {
    if (other is! AzkarColors) {
      return this;
    }
    return AzkarColors(
      background: t < 0.5 ? background : other.background,
      backgroundColors: <Color>[
        Color.lerp(backgroundColors[0], other.backgroundColors[0], t)!,
        Color.lerp(backgroundColors[1], other.backgroundColors[1], t)!,
        Color.lerp(backgroundColors[2], other.backgroundColors[2], t)!,
      ],
      scrim: <Color>[
        Color.lerp(scrim[0], other.scrim[0], t)!,
        Color.lerp(scrim[1], other.scrim[1], t)!,
        Color.lerp(scrim[2], other.scrim[2], t)!,
      ],
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldSoft: Color.lerp(goldSoft, other.goldSoft, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      isLight: t < 0.5 ? isLight : other.isLight,
    );
  }
}

ThemeData azkarTheme(BackgroundChoice background) {
  final AzkarColors colors = AzkarColors.forBackground(background);
  final Brightness brightness = colors.isLight ? Brightness.light : Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'Naskh',
    scaffoldBackgroundColor: colors.backgroundColors[1],
    colorScheme: ColorScheme.fromSeed(seedColor: colors.gold, brightness: brightness).copyWith(
      primary: colors.gold,
      secondary: colors.goldSoft,
      surface: colors.card,
    ),
    splashFactory: InkSparkle.splashFactory,
    extensions: <ThemeExtension<dynamic>>[colors],
  );
}
