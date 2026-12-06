import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/azkar_theme.dart';

/// خلفية الشاشة: تدرّج داكن أو فاتح، أو صورة طبيعية مع طبقة تعتيم تحفظ وضوح الذكر.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AzkarColors colors = AzkarColors.of(context);
    final String? asset = colors.asset;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: colors.isLight ? Brightness.dark : Brightness.light,
        statusBarBrightness: colors.isLight ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors.backgroundColors,
          ),
        ),
        child: Stack(
          children: <Widget>[
            if (asset != null)
              Positioned.fill(
                child: Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            if (asset != null)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: colors.scrim,
                      stops: const <double>[0, 0.42, 1],
                    ),
                  ),
                ),
              ),
            if (!colors.isLight) ...<Widget>[
              Positioned(
                top: -120,
                left: -60,
                child: _Glow(size: 320, color: colors.gold.withValues(alpha: asset == null ? 0.05 : 0.03)),
              ),
              Positioned(
                bottom: -140,
                right: -80,
                child: _Glow(
                  size: 360,
                  color: const Color(0xFF2E8B74).withValues(alpha: asset == null ? 0.12 : 0.06),
                ),
              ),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: <Color>[color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}
