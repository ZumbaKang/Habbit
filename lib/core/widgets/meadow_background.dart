import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class MeadowBackground extends StatelessWidget {
  const MeadowBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFEFF7F1),
            HabbitColors.mist,
            Color(0xFFDCEFDF),
            Color(0xFFF4F8E8),
          ],
          stops: [0, 0.35, 0.7, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -40,
            child: _Blob(color: HabbitColors.meadowSoft.withValues(alpha: 0.22), size: 220),
          ),
          Positioned(
            bottom: 40,
            left: -60,
            child: _Blob(color: HabbitColors.carrot.withValues(alpha: 0.12), size: 180),
          ),
          Positioned(
            top: 180,
            left: 40,
            child: _Blob(color: HabbitColors.leafWash.withValues(alpha: 0.55), size: 90),
          ),
          child,
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}
