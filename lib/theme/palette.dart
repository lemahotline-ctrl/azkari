import 'package:flutter/material.dart';

/// ألوان التطبيق: أخضر ليلي هادي وذهبي.
class Palette {
  static const Color bgTop = Color(0xFF0C2F2A);
  static const Color bgMid = Color(0xFF08211E);
  static const Color bgBottom = Color(0xFF04100E);
  static const Color gold = Color(0xFFE3C489);
  static const Color goldSoft = Color(0xFFB99B62);
  static const Color text = Color(0xFFF4EFE4);
  static const Color muted = Color(0xFF9DB4AC);
  static const Color card = Color(0xFF10312B);

  static const LinearGradient background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[bgTop, bgMid, bgBottom],
  );
}
