import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../data/models/analytics_models.dart';

class PerformanceTrendChart extends StatelessWidget {
  const PerformanceTrendChart({
    super.key,
    required this.points,
    this.benchmarkPercent = 60.0,
  });

  final List<ScoreTrendPoint> points;
  final double benchmarkPercent;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      height: 176,
      child: CustomPaint(
        painter: _PerformanceTrendPainter(
          points: points,
          benchmarkPercent: benchmarkPercent,
          isDark: isDark,
        ),
      ),
    );
  }
}

class _PerformanceTrendPainter extends CustomPainter {
  const _PerformanceTrendPainter({
    required this.points,
    required this.benchmarkPercent,
    required this.isDark,
  });

  final List<ScoreTrendPoint> points;
  final double benchmarkPercent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPad = 32;
    const double rightPad = 14;
    const double topPad = 14;
    const double bottomPad = 24;

    final double chartWidth = math.max(10, size.width - leftPad - rightPad);
    final double chartHeight = math.max(10, size.height - topPad - bottomPad);

    final Paint gridPaint = Paint()
      ..color = (isDark ? Colors.white : AppColors.primary).withValues(
        alpha: 0.08,
      )
      ..strokeWidth = 1;

    // Horizontal grid lines at 0%, 50%, 100%
    for (final double pct in <double>[0, 50, 100]) {
      final double y = topPad + chartHeight * (1 - (pct / 100.0));
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartWidth, y),
        gridPaint,
      );
      _drawLabel(
        canvas,
        '${pct.round()}%',
        Offset(0, y - 6),
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      );
    }

    // 60% Benchmark reference line
    final double benchY =
        topPad + chartHeight * (1 - (benchmarkPercent / 100.0));
    canvas.drawLine(
      Offset(leftPad, benchY),
      Offset(leftPad + chartWidth, benchY),
      Paint()
        ..color = AppColors.warning.withValues(alpha: 0.45)
        ..strokeWidth = 1.2,
    );

    if (points.isEmpty) {
      return;
    }

    final List<Offset> coords = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final double xRatio = points.length == 1
          ? 0.5
          : (i / (points.length - 1));
      final double x = leftPad + chartWidth * xRatio;
      final double yRatio = (points[i].scorePercent.clamp(0.0, 100.0)) / 100.0;
      final double y = topPad + chartHeight * (1 - yRatio);
      coords.add(Offset(x, y));

      _drawLabel(
        canvas,
        points[i].label,
        Offset(x - 8, topPad + chartHeight + 6),
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      );
    }

    if (coords.length >= 2) {
      final Path linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (int i = 1; i < coords.length; i++) {
        linePath.lineTo(coords[i].dx, coords[i].dy);
      }

      final Path areaPath = Path.from(linePath)
        ..lineTo(coords.last.dx, topPad + chartHeight)
        ..lineTo(coords.first.dx, topPad + chartHeight)
        ..close();

      canvas.drawPath(
        areaPath,
        Paint()..color = AppColors.accent.withValues(alpha: 0.14),
      );

      canvas.drawPath(
        linePath,
        Paint()
          ..color = AppColors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (int i = 0; i < coords.length; i++) {
      final Offset pt = coords[i];
      final bool failed = points[i].passed == false;
      canvas.drawCircle(
        pt,
        4.5,
        Paint()..color = failed ? AppColors.danger : AppColors.accent,
      );
      canvas.drawCircle(
        pt,
        2.0,
        Paint()..color = isDark ? AppColors.darkCard : AppColors.lightCard,
      );
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset offset, Color color) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _PerformanceTrendPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.isDark != isDark;
  }
}

class DailyActivityBarChart extends StatelessWidget {
  const DailyActivityBarChart({
    super.key,
    required this.days,
    required this.dailyGoal,
  });

  final List<DailyActivityPoint> days;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final TextTheme textTheme = Theme.of(context).textTheme;

    int maxCount = math.max(dailyGoal, 5);
    for (final DailyActivityPoint d in days) {
      if (d.questionsAnswered > maxCount) {
        maxCount = d.questionsAnswered;
      }
    }

    return SizedBox(
      height: 148,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: days.map((DailyActivityPoint day) {
          final double barHeight = maxCount > 0
              ? ((day.questionsAnswered / maxCount) * 96).clamp(6.0, 96.0)
              : 6.0;
          final bool metGoal =
              day.questionsAnswered >= dailyGoal && day.questionsAnswered > 0;
          final Color barColor = day.questionsAnswered == 0
              ? (isDark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.lightSurfaceElevated)
              : (metGoal
                    ? AppColors.accent
                    : AppColors.accent.withValues(alpha: 0.65));

          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Text(
                  '${day.questionsAnswered}',
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 22,
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(AppRadii.xs),
                  ),
                ),
                const SizedBox(height: 6),
                Text(day.dayLabel, style: textTheme.labelSmall),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
