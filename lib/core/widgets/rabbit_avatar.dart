import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class RabbitAvatar extends StatefulWidget {
  const RabbitAvatar({
    super.key,
    this.size = 180,
    this.happy = true,
    this.bounce = false,
  });

  final double size;
  final bool happy;
  final bool bounce;

  @override
  State<RabbitAvatar> createState() => _RabbitAvatarState();
}

class _RabbitAvatarState extends State<RabbitAvatar> with TickerProviderStateMixin {
  late final AnimationController _idle;
  late final AnimationController _react;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
    _react = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  }

  @override
  void didUpdateWidget(covariant RabbitAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.bounce && !oldWidget.bounce) {
      _react.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _react.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_idle, _react]),
      builder: (context, child) {
        final bob = math.sin(_idle.value * math.pi) * 6;
        final bounce = Curves.easeOutBack.transform(_react.value) * -18;
        return Transform.translate(
          offset: Offset(0, bob + bounce),
          child: child,
        );
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _RabbitPainter(happy: widget.happy),
        ),
      ),
    );
  }
}

class _RabbitPainter extends CustomPainter {
  _RabbitPainter({required this.happy});

  final bool happy;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bodyPaint = Paint()..color = HabbitColors.rabbitFur;
    final earInner = Paint()..color = HabbitColors.rabbitAccent;
    final outline = Paint()
      ..color = HabbitColors.meadowDeep.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.02;

    // Ears
    final leftEar = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.02, w * 0.16, h * 0.42),
      Radius.circular(w * 0.1),
    );
    final rightEar = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.62, h * 0.02, w * 0.16, h * 0.42),
      Radius.circular(w * 0.1),
    );
    canvas.drawRRect(leftEar, bodyPaint);
    canvas.drawRRect(rightEar, bodyPaint);
    canvas.drawRRect(leftEar, outline);
    canvas.drawRRect(rightEar, outline);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.255, h * 0.08, w * 0.09, h * 0.28),
        Radius.circular(w * 0.08),
      ),
      earInner,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.655, h * 0.08, w * 0.09, h * 0.28),
        Radius.circular(w * 0.08),
      ),
      earInner,
    );

    // Head / body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.15, h * 0.32, w * 0.7, h * 0.58),
      Radius.circular(w * 0.32),
    );
    canvas.drawRRect(body, bodyPaint);
    canvas.drawRRect(body, outline);

    // Cheeks
    canvas.drawCircle(Offset(w * 0.28, h * 0.62), w * 0.06, earInner);
    canvas.drawCircle(Offset(w * 0.72, h * 0.62), w * 0.06, earInner);

    // Eyes
    final eyePaint = Paint()..color = HabbitColors.ink;
    canvas.drawCircle(Offset(w * 0.38, h * 0.55), w * 0.035, eyePaint);
    canvas.drawCircle(Offset(w * 0.62, h * 0.55), w * 0.035, eyePaint);
    final shine = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.39, h * 0.54), w * 0.012, shine);
    canvas.drawCircle(Offset(w * 0.63, h * 0.54), w * 0.012, shine);

    // Nose
    final nose = Path()
      ..moveTo(w * 0.5, h * 0.62)
      ..lineTo(w * 0.47, h * 0.66)
      ..lineTo(w * 0.53, h * 0.66)
      ..close();
    canvas.drawPath(nose, Paint()..color = HabbitColors.carrot);

    // Mouth
    final mouth = Path();
    if (happy) {
      mouth.moveTo(w * 0.44, h * 0.69);
      mouth.quadraticBezierTo(w * 0.5, h * 0.74, w * 0.56, h * 0.69);
    } else {
      mouth.moveTo(w * 0.44, h * 0.72);
      mouth.quadraticBezierTo(w * 0.5, h * 0.68, w * 0.56, h * 0.72);
    }
    canvas.drawPath(
      mouth,
      Paint()
        ..color = HabbitColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.018
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RabbitPainter oldDelegate) => oldDelegate.happy != happy;
}
