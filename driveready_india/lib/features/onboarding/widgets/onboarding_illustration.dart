import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/design_tokens.dart';

class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({super.key, required this.stepIndex});

  final int stepIndex;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      height: 236,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: AppRadii.borderRadiusLg,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: isDark
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: AppRadii.borderRadiusLg,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: _SubtleGridPainter(isDark: isDark),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: switch (stepIndex) {
                  0 => const _TrafficSignsVisual(),
                  1 => const _PracticeQuizVisual(),
                  _ => const _MockExamVisual(),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubtleGridPainter extends CustomPainter {
  const _SubtleGridPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = (isDark ? Colors.white : AppColors.primary).withValues(
        alpha: 0.035,
      )
      ..strokeWidth = 1;

    const double step = 24;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SubtleGridPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

class _TrafficSignsVisual extends StatelessWidget {
  const _TrafficSignsVisual();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        _SignTile(
          label: 'Mandatory',
          accent: const Color(0xFFDC2626),
          painter: _StopSignPainter(),
        ),
        _SignTile(
          label: 'Cautionary',
          accent: const Color(0xFFD97706),
          painter: _WarningTrianglePainter(),
        ),
        _SignTile(
          label: 'Informatory',
          accent: const Color(0xFF2563EB),
          painter: _InformatorySignPainter(),
        ),
      ],
    );
  }
}

class _SignTile extends StatelessWidget {
  const _SignTile({
    required this.label,
    required this.accent,
    required this.painter,
  });

  final String label;
  final Color accent;
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 82,
          height: 82,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceElevated
                : AppColors.lightBackground,
            borderRadius: AppRadii.borderRadiusMd,
            border: Border.all(color: accent.withValues(alpha: 0.25)),
          ),
          child: CustomPaint(painter: painter),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _StopSignPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width * 0.44;
    final Path octagon = Path();
    for (int i = 0; i < 8; i++) {
      final double angle = (math.pi / 8) + (i * math.pi / 4);
      final Offset point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        octagon.moveTo(point.dx, point.dy);
      } else {
        octagon.lineTo(point.dx, point.dy);
      }
    }
    octagon.close();

    canvas.drawPath(octagon, Paint()..color = const Color(0xFFDC2626));
    canvas.drawPath(
      octagon,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    final TextPainter textPainter = TextPainter(
      text: const TextSpan(
        text: 'STOP',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WarningTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Path triangle = Path()
      ..moveTo(size.width / 2, size.height * 0.1)
      ..lineTo(size.width * 0.92, size.height * 0.86)
      ..lineTo(size.width * 0.08, size.height * 0.86)
      ..close();

    canvas.drawPath(triangle, Paint()..color = Colors.white);
    canvas.drawPath(
      triangle,
      Paint()
        ..color = const Color(0xFFDC2626)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeJoin = StrokeJoin.round,
    );

    final Paint markPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width / 2, size.height * 0.38),
      Offset(size.width / 2, size.height * 0.62),
      markPaint,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.73),
      2.2,
      Paint()..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _InformatorySignPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final RRect board = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.12,
        size.height * 0.12,
        size.width * 0.76,
        size.height * 0.76,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(board, Paint()..color = const Color(0xFF1D4ED8));
    canvas.drawRRect(
      board,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final TextPainter textPainter = TextPainter(
      text: const TextSpan(
        text: 'P',
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PracticeQuizVisual extends StatelessWidget {
  const _PracticeQuizVisual();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? AppColors.accentDarkSoft : AppColors.accentSoft,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: const Text(
              'Right of Way • Q12',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _QuizOptionPreview(
            label: 'Give way to emergency vehicles immediately',
            isSelected: true,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _QuizOptionPreview(
            label: 'Maintain speed and honk continuously',
            isSelected: false,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _QuizOptionPreview extends StatelessWidget {
  const _QuizOptionPreview({
    required this.label,
    required this.isSelected,
    required this.isDark,
  });

  final String label;
  final bool isSelected;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected
            ? (isDark ? AppColors.accentDarkSoft : AppColors.accentSoft)
            : (isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lightBackground),
        borderRadius: AppRadii.borderRadiusSm,
        border: Border.all(
          color: isSelected
              ? AppColors.accent
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            isSelected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: isSelected ? AppColors.accent : AppColors.lightTextSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MockExamVisual extends StatelessWidget {
  const _MockExamVisual();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: AppRadii.borderRadiusSm,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'CBT Mock Exam',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.timer_outlined,
                      color: AppColors.accent,
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '09:45',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List<Widget>.generate(10, (int index) {
              final bool isAnswered = index < 6;
              final bool isCurrent = index == 6;
              return Container(
                width: 42,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isAnswered
                      ? AppColors.accent
                      : (isCurrent
                            ? AppColors.primary
                            : (isDark
                                  ? AppColors.darkSurfaceElevated
                                  : AppColors.lightBackground)),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCurrent
                        ? AppColors.accent
                        : (isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder),
                  ),
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: (isAnswered || isCurrent)
                        ? Colors.white
                        : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
