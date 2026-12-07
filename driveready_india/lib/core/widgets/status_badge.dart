import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';

enum StatusBadgeTone { success, warning, danger, info, neutral }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final StatusBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg;
    Color fg;

    switch (tone) {
      case StatusBadgeTone.success:
        bg = isDark
            ? AppColors.successBackgroundDark
            : AppColors.successBackgroundLight;
        fg = isDark ? const Color(0xFF4ADE80) : AppColors.success;
      case StatusBadgeTone.warning:
        bg = isDark
            ? AppColors.warningBackgroundDark
            : AppColors.warningBackgroundLight;
        fg = isDark ? const Color(0xFFFBBF24) : AppColors.warning;
      case StatusBadgeTone.danger:
        bg = isDark
            ? AppColors.dangerBackgroundDark
            : AppColors.dangerBackgroundLight;
        fg = isDark ? const Color(0xFFF87171) : AppColors.danger;
      case StatusBadgeTone.info:
        bg = isDark
            ? AppColors.infoBackgroundDark
            : AppColors.infoBackgroundLight;
        fg = isDark ? const Color(0xFF60A5FA) : AppColors.info;
      case StatusBadgeTone.neutral:
        bg = isDark
            ? AppColors.darkSurfaceElevated
            : AppColors.lightSurfaceElevated;
        fg = isDark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: AppSpacing.xxs + 2),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
