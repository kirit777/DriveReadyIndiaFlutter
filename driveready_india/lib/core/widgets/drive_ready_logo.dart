import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class DriveReadyLogo extends StatelessWidget {
  const DriveReadyLogo({
    super.key,
    this.size = 76,
    this.wheelRotationRadians = 0,
  });

  final double size;
  final double wheelRotationRadians;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'DriveReady India Logo',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(size * 0.26),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.35),
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.22),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: CustomPaint(
          painter: _DriveReadyLogoPainter(
            wheelRotationRadians: wheelRotationRadians,
          ),
        ),
      ),
    );
  }
}

class _DriveReadyLogoPainter extends CustomPainter {
  const _DriveReadyLogoPainter({required this.wheelRotationRadians});

  final double wheelRotationRadians;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width * 0.30;

    // Subtle highway horizon arc
    final Paint roadArcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.035
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: size.width * 0.39),
      math.pi * 0.15,
      math.pi * 0.70,
      false,
      roadArcPaint,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(wheelRotationRadians);

    // Outer steering ring
    final Paint ringPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.068;
    canvas.drawCircle(Offset.zero, radius, ringPaint);

    // Emerald top-right directional highlight
    final Paint accentArcPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.068
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius),
      -math.pi * 0.72,
      math.pi * 0.44,
      false,
      accentArcPaint,
    );

    // Steering spokes
    final Paint spokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.052
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(-radius * 0.85, 0),
      Offset(radius * 0.85, 0),
      spokePaint,
    );
    canvas.drawLine(
      Offset.zero,
      Offset(0, radius * 0.85),
      spokePaint,
    );

    // Center hub
    final Paint hubOuterPaint = Paint()..color = AppColors.accent;
    final Paint hubInnerPaint = Paint()..color = AppColors.primary;
    canvas.drawCircle(Offset.zero, size.width * 0.095, hubOuterPaint);
    canvas.drawCircle(Offset.zero, size.width * 0.04, hubInnerPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DriveReadyLogoPainter oldDelegate) {
    return oldDelegate.wheelRotationRadians != wheelRotationRadians;
  }
}
