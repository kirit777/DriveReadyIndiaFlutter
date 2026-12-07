import 'package:flutter/material.dart';
import '../../../app/localization/generated/app_localizations.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/dashboard_summary.dart';

class MockTestHeroCard extends StatelessWidget {
  const MockTestHeroCard({
    super.key,
    required this.stateName,
    required this.stateCode,
    required this.onStartMockTest,
  });

  final String stateName;
  final String stateCode;
  final VoidCallback onStartMockTest;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: AppSpacing.cardPaddingLarge,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadii.borderRadiusLg,
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.25),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 14,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$stateCode • CBT Simulation',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.timer_outlined,
                size: 20,
                color: Colors.white70,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.startMockTestTitle,
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs + 2),
          Text(
            l10n.startMockTestSubtitle(stateName),
            style: textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.startMockTestAction,
            icon: Icons.play_arrow_rounded,
            variant: AppButtonVariant.accent,
            onPressed: onStartMockTest,
          ),
        ],
      ),
    );
  }
}

class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({
    super.key,
    required this.todayDone,
    required this.dailyGoal,
    required this.streakDays,
  });

  final int todayDone;
  final int dailyGoal;
  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double ratio = dailyGoal <= 0
        ? 0.0
        : (todayDone / dailyGoal).clamp(0.0, 1.0);
    final int percent = (ratio * 100).round();

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.dailyGoalTitle,
                  style: textTheme.titleMedium,
                ),
              ),
              StatusBadge(
                label: l10n.dayStreakLabel(streakDays),
                tone: streakDays > 0
                    ? StatusBadgeTone.warning
                    : StatusBadgeTone.neutral,
                icon: Icons.local_fire_department_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                l10n.questionsTodayLabel(todayDone, dailyGoal),
                style: textTheme.bodySmall,
              ),
              Text(
                '$percent%',
                style: AppTypography.tabularMetric(
                  textTheme.labelLarge!.copyWith(color: AppColors.accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lightSurfaceElevated,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class MetricStatTile extends StatelessWidget {
  const MetricStatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: accentColor),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: AppTypography.tabularMetric(textTheme.headlineSmall!),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class QuickShortcutTile extends StatelessWidget {
  const QuickShortcutTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: AppSpacing.cardPadding,
      onTap: onTap,
      semanticLabel: '$title, $subtitle',
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LatestTestResultCard extends StatelessWidget {
  const LatestTestResultCard({
    super.key,
    required this.result,
    required this.onReviewTap,
  });

  final LatestTestSummary result;
  final VoidCallback onReviewTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int scorePct = result.scorePercent.round();
    final bool? passed = result.passed;

    return AppCard(
      padding: AppSpacing.cardPadding,
      onTap: onReviewTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: (passed == false ? AppColors.danger : AppColors.accent)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Text(
              '$scorePct%',
              style: AppTypography.tabularMetric(
                textTheme.titleMedium!.copyWith(
                  color: passed == false ? AppColors.danger : AppColors.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  result.mode == 'mock'
                      ? 'RTO Mock Test (${result.stateCode})'
                      : 'Practice Assessment',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${result.correctCount} of ${result.totalQuestions} correct',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (passed != null)
            StatusBadge(
              label: passed ? 'PASS' : 'RETRY',
              tone: passed ? StatusBadgeTone.success : StatusBadgeTone.warning,
            ),
        ],
      ),
    );
  }
}
