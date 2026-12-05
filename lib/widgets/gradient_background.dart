import 'package:flutter/material.dart';

import '../theme/palette.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: Palette.background),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -120,
            left: -60,
            child: _Glow(size: 320, color: Palette.gold.withValues(alpha: 0.05)),
          ),
          Positioned(
            bottom: -140,
            right: -80,
            child: _Glow(size: 360, color: const Color(0xFF2E8B74).withValues(alpha: 0.12)),
          ),
          child,
        ],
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
