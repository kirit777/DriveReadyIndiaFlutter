import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';

enum AppButtonVariant { primary, accent, secondary, ghost }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isExpanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final TextTheme textTheme = Theme.of(context).textTheme;

    Color backgroundColor;
    Color foregroundColor;
    BorderSide? borderSide;

    switch (variant) {
      case AppButtonVariant.primary:
        backgroundColor = isDark ? AppColors.accent : AppColors.primary;
        foregroundColor = isDark ? const Color(0xFF072219) : Colors.white;
      case AppButtonVariant.accent:
        backgroundColor = AppColors.accent;
        foregroundColor = Colors.white;
      case AppButtonVariant.secondary:
        backgroundColor = isDark ? AppColors.darkCard : AppColors.lightCard;
        foregroundColor = isDark
            ? AppColors.darkTextPrimary
            : AppColors.lightTextPrimary;
        borderSide = BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        );
      case AppButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        foregroundColor = isDark ? AppColors.accent : AppColors.primary;
    }

    final Widget content = Row(
      mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (isLoading) ...<Widget>[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ] else if (icon != null) ...<Widget>[
          Icon(icon, size: 19, color: foregroundColor),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelLarge?.copyWith(color: foregroundColor),
          ),
        ),
      ],
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppAccessibility.minTapTarget,
      ),
      child: SizedBox(
        width: isExpanded ? double.infinity : null,
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            elevation: 0,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm + 2,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: AppRadii.borderRadiusSm,
              side: borderSide ?? BorderSide.none,
            ),
          ),
          child: content,
        ),
      ),
    );
  }
}
