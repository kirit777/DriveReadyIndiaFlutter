import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../data/models/learning_models.dart';

class IndianTrafficSignWidget extends StatelessWidget {
  const IndianTrafficSignWidget({
    super.key,
    required this.signId,
    required this.category,
    this.size = 72,
  });

  final String signId;
  final SignCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IndianTrafficSignPainter(
          signId: signId,
          category: category,
        ),
      ),
    );
  }
}

class _IndianTrafficSignPainter extends CustomPainter {
  const _IndianTrafficSignPainter({
    required this.signId,
    required this.category,
  });

  final String signId;
  final SignCategory category;

  static const Color _red = Color(0xFFD92D20);
  static const Color _blue = Color(0xFF1D4ED8);
  static const Color _ink = Color(0xFF111827);

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);

    if (signId == 'sign_stop') {
      _paintStopOctagon(canvas, size, center);
      return;
    }
    if (signId == 'sign_give_way') {
      _paintInvertedTriangle(canvas, size);
      return;
    }

    switch (category) {
      case SignCategory.mandatory:
        final bool isCompulsoryBlue = signId.startsWith('sign_compulsory_');
        if (isCompulsoryBlue) {
          _paintBlueCircleSign(canvas, size, center);
        } else {
          _paintRedCircleSign(canvas, size, center);
        }
      case SignCategory.cautionary:
        _paintCautionaryTriangleSign(canvas, size, center);
      case SignCategory.informatory:
        _paintInformatoryBoardSign(canvas, size, center);
    }
  }

  void _paintStopOctagon(Canvas canvas, Size size, Offset center) {
    final double r = size.width * 0.45;
    final Path path = Path();
    for (int i = 0; i < 8; i++) {
      final double angle = (math.pi / 8) + (i * math.pi / 4);
      final Offset p = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = _red);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.035,
    );
    _drawCenteredText(
      canvas,
      size,
      'STOP',
      Colors.white,
      size.width * 0.21,
    );
  }

  void _paintInvertedTriangle(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(size.width * 0.08, size.height * 0.14)
      ..lineTo(size.width * 0.92, size.height * 0.14)
      ..lineTo(size.width * 0.50, size.height * 0.88)
      ..close();

    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
      path,
      Paint()
        ..color = _red
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.09
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintBlueCircleSign(Canvas canvas, Size size, Offset center) {
    final double r = size.width * 0.44;
    canvas.drawCircle(center, r, Paint()..color = _blue);
    canvas.drawCircle(
      center,
      r * 0.92,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.025,
    );

    final Paint arrowPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    switch (signId) {
      case 'sign_compulsory_left':
        _drawArrow(
          canvas,
          Offset(center.dx + r * 0.28, center.dy - r * 0.28),
          Offset(center.dx - r * 0.28, center.dy + r * 0.28),
          arrowPaint,
          size.width * 0.13,
        );
      case 'sign_compulsory_ahead':
        _drawArrow(
          canvas,
          Offset(center.dx, center.dy + r * 0.45),
          Offset(center.dx, center.dy - r * 0.45),
          arrowPaint,
          size.width * 0.14,
        );
      case 'sign_compulsory_turn_right':
        final Path p = Path()
          ..moveTo(center.dx - r * 0.22, center.dy + r * 0.42)
          ..lineTo(center.dx - r * 0.22, center.dy - r * 0.08)
          ..lineTo(center.dx + r * 0.36, center.dy - r * 0.08);
        canvas.drawPath(p, arrowPaint);
        _drawArrowHead(
          canvas,
          Offset(center.dx + r * 0.36, center.dy - r * 0.08),
          0,
          arrowPaint,
          size.width * 0.13,
        );
      case 'sign_compulsory_horn':
        _drawHornSymbol(canvas, center, size.width * 0.24, Colors.white);
      default:
        _drawArrow(
          canvas,
          Offset(center.dx, center.dy + r * 0.4),
          Offset(center.dx, center.dy - r * 0.4),
          arrowPaint,
          size.width * 0.14,
        );
    }
  }

  void _paintRedCircleSign(Canvas canvas, Size size, Offset center) {
    final double r = size.width * 0.44;
    canvas.drawCircle(center, r, Paint()..color = Colors.white);

    final Paint symbolPaint = Paint()
      ..color = _ink
      ..strokeWidth = size.width * 0.065
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    bool drawSlash = true;
    bool drawDoubleCross = false;

    switch (signId) {
      case 'sign_no_entry':
        drawSlash = false;
        canvas.drawCircle(center, r * 0.88, Paint()..color = _red);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center,
              width: r * 1.15,
              height: r * 0.30,
            ),
            const Radius.circular(3),
          ),
          Paint()..color = Colors.white,
        );
      case 'sign_straight_prohibited':
        _drawArrow(
          canvas,
          Offset(center.dx, center.dy + r * 0.42),
          Offset(center.dx, center.dy - r * 0.42),
          symbolPaint,
          size.width * 0.13,
        );
      case 'sign_one_way':
        drawSlash = false;
        _drawArrow(
          canvas,
          Offset(center.dx, center.dy + r * 0.44),
          Offset(center.dx, center.dy - r * 0.44),
          symbolPaint..color = _blue,
          size.width * 0.14,
        );
      case 'sign_right_turn_prohibited':
        final Path p = Path()
          ..moveTo(center.dx - r * 0.22, center.dy + r * 0.40)
          ..lineTo(center.dx - r * 0.22, center.dy - r * 0.08)
          ..lineTo(center.dx + r * 0.34, center.dy - r * 0.08);
        canvas.drawPath(p, symbolPaint);
        _drawArrowHead(
          canvas,
          Offset(center.dx + r * 0.34, center.dy - r * 0.08),
          0,
          symbolPaint,
          size.width * 0.12,
        );
      case 'sign_left_turn_prohibited':
        final Path p = Path()
          ..moveTo(center.dx + r * 0.22, center.dy + r * 0.40)
          ..lineTo(center.dx + r * 0.22, center.dy - r * 0.08)
          ..lineTo(center.dx - r * 0.34, center.dy - r * 0.08);
        canvas.drawPath(p, symbolPaint);
        _drawArrowHead(
          canvas,
          Offset(center.dx - r * 0.34, center.dy - r * 0.08),
          math.pi,
          symbolPaint,
          size.width * 0.12,
        );
      case 'sign_uturn_prohibited':
        final Path p = Path()
          ..moveTo(center.dx + r * 0.24, center.dy + r * 0.36)
          ..lineTo(center.dx + r * 0.24, center.dy - r * 0.12)
          ..arcToPoint(
            Offset(center.dx - r * 0.24, center.dy - r * 0.12),
            radius: Radius.circular(r * 0.24),
            clockwise: false,
          )
          ..lineTo(center.dx - r * 0.24, center.dy + r * 0.32);
        canvas.drawPath(p, symbolPaint);
        _drawArrowHead(
          canvas,
          Offset(center.dx - r * 0.24, center.dy + r * 0.32),
          math.pi / 2,
          symbolPaint,
          size.width * 0.11,
        );
      case 'sign_overtaking_prohibited':
        // Two cars side by side
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(center.dx + r * 0.25, center.dy + r * 0.04),
              width: r * 0.32,
              height: r * 0.44,
            ),
            const Radius.circular(4),
          ),
          Paint()..color = _ink,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(center.dx - r * 0.24, center.dy - r * 0.04),
              width: r * 0.32,
              height: r * 0.44,
            ),
            const Radius.circular(4),
          ),
          Paint()..color = _red,
        );
      case 'sign_horn_prohibited':
        _drawHornSymbol(canvas, center, size.width * 0.24, _ink);
      case 'sign_speed_limit_50':
        drawSlash = false;
        _drawCenteredText(canvas, size, '50', _ink, size.width * 0.31);
      case 'sign_no_parking':
        canvas.drawCircle(center, r * 0.78, Paint()..color = _blue);
        _drawCenteredText(canvas, size, 'P', Colors.white, size.width * 0.34);
      case 'sign_no_stopping':
        drawSlash = false;
        drawDoubleCross = true;
        canvas.drawCircle(center, r * 0.78, Paint()..color = _blue);
      default:
        _drawCenteredText(canvas, size, '!', _ink, size.width * 0.32);
    }

    final Paint redBorder = Paint()
      ..color = _red
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.095;
    canvas.drawCircle(center, r * 0.88, redBorder);

    if (drawSlash) {
      final double offset = r * 0.62;
      canvas.drawLine(
        Offset(center.dx - offset, center.dy - offset),
        Offset(center.dx + offset, center.dy + offset),
        Paint()
          ..color = _red
          ..strokeWidth = size.width * 0.085,
      );
    }
    if (drawDoubleCross) {
      final double offset = r * 0.58;
      final Paint crossPaint = Paint()
        ..color = _red
        ..strokeWidth = size.width * 0.085;
      canvas.drawLine(
        Offset(center.dx - offset, center.dy - offset),
        Offset(center.dx + offset, center.dy + offset),
        crossPaint,
      );
      canvas.drawLine(
        Offset(center.dx + offset, center.dy - offset),
        Offset(center.dx - offset, center.dy + offset),
        crossPaint,
      );
    }
  }

  void _paintCautionaryTriangleSign(Canvas canvas, Size size, Offset center) {
    final Path triangle = Path()
      ..moveTo(size.width * 0.50, size.height * 0.10)
      ..lineTo(size.width * 0.92, size.height * 0.86)
      ..lineTo(size.width * 0.08, size.height * 0.86)
      ..close();

    canvas.drawPath(triangle, Paint()..color = Colors.white);
    canvas.drawPath(
      triangle,
      Paint()
        ..color = _red
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.08
        ..strokeJoin = StrokeJoin.round,
    );

    final Offset symbolCenter = Offset(center.dx, size.height * 0.61);
    final Paint strokePaint = Paint()
      ..color = _ink
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    switch (signId) {
      case 'sign_right_curve':
        final Path p = Path()
          ..moveTo(symbolCenter.dx - size.width * 0.06, symbolCenter.dy + size.height * 0.15)
          ..lineTo(symbolCenter.dx - size.width * 0.06, symbolCenter.dy)
          ..quadraticBezierTo(
            symbolCenter.dx - size.width * 0.06,
            symbolCenter.dy - size.height * 0.13,
            symbolCenter.dx + size.width * 0.10,
            symbolCenter.dy - size.height * 0.15,
          );
        canvas.drawPath(p, strokePaint);
      case 'sign_left_curve':
        final Path p = Path()
          ..moveTo(symbolCenter.dx + size.width * 0.06, symbolCenter.dy + size.height * 0.15)
          ..lineTo(symbolCenter.dx + size.width * 0.06, symbolCenter.dy)
          ..quadraticBezierTo(
            symbolCenter.dx + size.width * 0.06,
            symbolCenter.dy - size.height * 0.13,
            symbolCenter.dx - size.width * 0.10,
            symbolCenter.dy - size.height * 0.15,
          );
        canvas.drawPath(p, strokePaint);
      case 'sign_hairpin_right':
        final Path p = Path()
          ..moveTo(symbolCenter.dx - size.width * 0.09, symbolCenter.dy + size.height * 0.15)
          ..lineTo(symbolCenter.dx - size.width * 0.09, symbolCenter.dy - size.height * 0.06)
          ..arcToPoint(
            Offset(symbolCenter.dx + size.width * 0.09, symbolCenter.dy - size.height * 0.06),
            radius: Radius.circular(size.width * 0.09),
            clockwise: true,
          )
          ..lineTo(symbolCenter.dx + size.width * 0.09, symbolCenter.dy + size.height * 0.15);
        canvas.drawPath(p, strokePaint);
      case 'sign_narrow_road':
      case 'sign_narrow_bridge':
        canvas.drawLine(
          Offset(symbolCenter.dx - size.width * 0.11, symbolCenter.dy + size.height * 0.15),
          Offset(symbolCenter.dx - size.width * 0.05, symbolCenter.dy - size.height * 0.15),
          strokePaint,
        );
        canvas.drawLine(
          Offset(symbolCenter.dx + size.width * 0.11, symbolCenter.dy + size.height * 0.15),
          Offset(symbolCenter.dx + size.width * 0.05, symbolCenter.dy - size.height * 0.15),
          strokePaint,
        );
      case 'sign_roundabout':
        canvas.drawCircle(symbolCenter, size.width * 0.11, strokePaint);
      case 'sign_crossroads':
        canvas.drawLine(
          Offset(symbolCenter.dx, symbolCenter.dy - size.height * 0.14),
          Offset(symbolCenter.dx, symbolCenter.dy + size.height * 0.14),
          strokePaint,
        );
        canvas.drawLine(
          Offset(symbolCenter.dx - size.width * 0.13, symbolCenter.dy),
          Offset(symbolCenter.dx + size.width * 0.13, symbolCenter.dy),
          strokePaint,
        );
      case 'sign_steep_ascent':
        final Path hill = Path()
          ..moveTo(symbolCenter.dx - size.width * 0.15, symbolCenter.dy + size.height * 0.12)
          ..lineTo(symbolCenter.dx + size.width * 0.15, symbolCenter.dy - size.height * 0.08)
          ..lineTo(symbolCenter.dx + size.width * 0.15, symbolCenter.dy + size.height * 0.12)
          ..close();
        canvas.drawPath(hill, Paint()..color = _ink);
      case 'sign_level_crossing':
        // Railway track rails & sleepers
        canvas.drawLine(
          Offset(symbolCenter.dx - size.width * 0.06, symbolCenter.dy - size.height * 0.15),
          Offset(symbolCenter.dx - size.width * 0.06, symbolCenter.dy + size.height * 0.15),
          strokePaint,
        );
        canvas.drawLine(
          Offset(symbolCenter.dx + size.width * 0.06, symbolCenter.dy - size.height * 0.15),
          Offset(symbolCenter.dx + size.width * 0.06, symbolCenter.dy + size.height * 0.15),
          strokePaint,
        );
        for (final double dy in <double>[-0.08, 0.0, 0.08]) {
          canvas.drawLine(
            Offset(symbolCenter.dx - size.width * 0.11, symbolCenter.dy + size.height * dy),
            Offset(symbolCenter.dx + size.width * 0.11, symbolCenter.dy + size.height * dy),
            strokePaint..strokeWidth = size.width * 0.035,
          );
        }
      default:
        // Warning / Pedestrian / School / Work exclamation motif
        canvas.drawLine(
          Offset(symbolCenter.dx, symbolCenter.dy - size.height * 0.14),
          Offset(symbolCenter.dx, symbolCenter.dy + size.height * 0.04),
          strokePaint,
        );
        canvas.drawCircle(
          Offset(symbolCenter.dx, symbolCenter.dy + size.height * 0.13),
          size.width * 0.03,
          Paint()..color = _ink,
        );
    }
  }

  void _paintInformatoryBoardSign(Canvas canvas, Size size, Offset center) {
    final RRect outer = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.12,
        size.height * 0.10,
        size.width * 0.76,
        size.height * 0.80,
      ),
      Radius.circular(size.width * 0.10),
    );
    canvas.drawRRect(outer, Paint()..color = _blue);

    final RRect inner = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.22,
        size.height * 0.20,
        size.width * 0.56,
        size.height * 0.60,
      ),
      Radius.circular(size.width * 0.06),
    );
    canvas.drawRRect(inner, Paint()..color = Colors.white);

    switch (signId) {
      case 'sign_hospital':
        _drawRedCross(canvas, center, size.width * 0.28);
      case 'sign_first_aid':
        _drawRedCross(canvas, center, size.width * 0.26);
      case 'sign_petrol_pump':
        _drawCenteredText(canvas, size, 'FUEL', _ink, size.width * 0.14);
      case 'sign_public_telephone':
        _drawCenteredText(canvas, size, 'TEL', _ink, size.width * 0.15);
      case 'sign_eating_place':
        _drawCenteredText(canvas, size, 'FOOD', _ink, size.width * 0.13);
      case 'sign_resting_place':
        _drawCenteredText(canvas, size, 'REST', _ink, size.width * 0.13);
      case 'sign_no_through_road':
        final Paint barPaint = Paint()
          ..color = _ink
          ..strokeWidth = size.width * 0.065;
        canvas.drawLine(
          Offset(center.dx, center.dy + size.height * 0.18),
          Offset(center.dx, center.dy - size.height * 0.12),
          barPaint,
        );
        canvas.drawLine(
          Offset(center.dx - size.width * 0.16, center.dy - size.height * 0.12),
          Offset(center.dx + size.width * 0.16, center.dy - size.height * 0.12),
          barPaint..color = _red,
        );
      case 'sign_parking_both':
        canvas.drawRRect(outer, Paint()..color = _blue);
        _drawCenteredText(canvas, size, 'P', Colors.white, size.width * 0.34);
      case 'sign_bus_stop':
        _drawCenteredText(canvas, size, 'BUS', _ink, size.width * 0.15);
      case 'sign_pedestrian_subway':
        _drawCenteredText(canvas, size, 'SUB', _ink, size.width * 0.15);
      default:
        _drawCenteredText(canvas, size, 'i', _blue, size.width * 0.28);
    }
  }

  void _drawRedCross(Canvas canvas, Offset center, double span) {
    final Paint crossPaint = Paint()
      ..color = _red
      ..strokeWidth = span * 0.34;
    canvas.drawLine(
      Offset(center.dx - span / 2, center.dy),
      Offset(center.dx + span / 2, center.dy),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - span / 2),
      Offset(center.dx, center.dy + span / 2),
      crossPaint,
    );
  }

  void _drawHornSymbol(
    Canvas canvas,
    Offset center,
    double span,
    Color color,
  ) {
    final Path horn = Path()
      ..moveTo(center.dx - span * 0.85, center.dy + span * 0.15)
      ..lineTo(center.dx + span * 0.25, center.dy + span * 0.15)
      ..lineTo(center.dx + span * 0.85, center.dy - span * 0.35)
      ..lineTo(center.dx + span * 0.85, center.dy + span * 0.45)
      ..lineTo(center.dx + span * 0.25, center.dy + span * 0.15);
    canvas.drawPath(
      horn,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  void _drawArrow(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
    double headSize,
  ) {
    canvas.drawLine(start, end, paint);
    final double angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
    _drawArrowHead(canvas, end, angle, paint, headSize);
  }

  void _drawArrowHead(
    Canvas canvas,
    Offset tip,
    double angle,
    Paint paint,
    double headSize,
  ) {
    final Offset p1 = Offset(
      tip.dx - headSize * math.cos(angle - math.pi / 4),
      tip.dy - headSize * math.sin(angle - math.pi / 4),
    );
    final Offset p2 = Offset(
      tip.dx - headSize * math.cos(angle + math.pi / 4),
      tip.dy - headSize * math.sin(angle + math.pi / 4),
    );
    canvas.drawLine(tip, p1, paint);
    canvas.drawLine(tip, p2, paint);
  }

  void _drawCenteredText(
    Canvas canvas,
    Size size,
    String text,
    Color color,
    double fontSize,
  ) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        (size.width - tp.width) / 2,
        (size.height - tp.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _IndianTrafficSignPainter oldDelegate) {
    return oldDelegate.signId != signId || oldDelegate.category != category;
  }
}

Color signCategoryColor(SignCategory category) {
  return switch (category) {
    SignCategory.mandatory => AppColors.danger,
    SignCategory.cautionary => AppColors.warning,
    SignCategory.informatory => AppColors.info,
  };
}
