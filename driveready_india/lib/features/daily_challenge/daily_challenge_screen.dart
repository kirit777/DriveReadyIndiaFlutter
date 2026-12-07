import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/practice_models.dart';
import '../../data/models/revision_models.dart';
import '../../data/repositories/revision_repository.dart';

class DailyChallengeScreen extends ConsumerWidget {
  const DailyChallengeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<DailyChallengeOverview> challengeAsync = ref.watch(
      dailyChallengeOverviewProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.dailyChallengeTitle)),
      body: SafeArea(
        child: challengeAsync.when(
          loading: () => LoadingStateView(message: l10n.loadingMessage),
          error: (Object err, StackTrace st) => Center(
            child: EmptyStateView(
              title: l10n.emptyStateDefaultTitle,
              subtitle: err.toString(),
            ),
          ),
          data: (DailyChallengeOverview overview) {
            final double goalRatio = overview.dailyGoal > 0
                ? (overview.todayQuestionsAnswered / overview.dailyGoal).clamp(
                    0.0,
                    1.0,
                  )
                : 0.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.xxl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Hero Daily Challenge Card
                      Container(
                        width: double.infinity,
                        padding: AppSpacing.cardPaddingLarge,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: AppRadii.borderRadiusLg,
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                StatusBadge(
                                  label: overview.dateKey,
                                  tone: StatusBadgeTone.info,
                                  icon: Icons.calendar_today_rounded,
                                ),
                                const Spacer(),
                                if (overview.isCompletedToday)
                                  StatusBadge(
                                    label: l10n.challengeCompletedBadge,
                                    tone: StatusBadgeTone.success,
                                    icon: Icons.check_circle_rounded,
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.dailyChallengeTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.dailyChallengeSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppButton(
                              label: l10n.startDailyChallengeAction,
                              icon: Icons.bolt_rounded,
                              variant: AppButtonVariant.accent,
                              onPressed: () {
                                context.push(
                                  AppRoutes.practiceSession,
                                  extra: PracticeSessionConfig(
                                    mode: PracticeMode.random,
                                    title: l10n.dailyChallengeTitle,
                                    questionCount:
                                        overview.challengeQuestionIds.length,
                                    specificQuestionIds:
                                        overview.challengeQuestionIds,
                                    isDailyChallenge: true,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Daily Goal & Streak Progress Card
                      AppCard(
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
                                  label: l10n.dayStreakLabel(
                                    overview.streakDays,
                                  ),
                                  tone: overview.streakDays > 0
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
                                  l10n.questionsTodayLabel(
                                    overview.todayQuestionsAnswered,
                                    overview.dailyGoal,
                                  ),
                                  style: textTheme.bodySmall,
                                ),
                                Text(
                                  '${(goalRatio * 100).round()}%',
                                  style: AppTypography.tabularMetric(
                                    textTheme.labelLarge!.copyWith(
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                              child: LinearProgressIndicator(
                                value: goalRatio,
                                minHeight: 8,
                                backgroundColor: isDark
                                    ? AppColors.darkSurfaceElevated
                                    : AppColors.lightSurfaceElevated,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Local Achievements
                      SectionHeader(title: l10n.achievementsTitle),
                      const SizedBox(height: AppSpacing.xs),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: overview.achievements.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (BuildContext context, int index) {
                          final DailyAchievementItem badge =
                              overview.achievements[index];
                          return AppCard(
                            padding: AppSpacing.cardPadding,
                            borderColor: badge.isUnlocked
                                ? AppColors.accent
                                : null,
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color:
                                        (badge.isUnlocked
                                                ? AppColors.accent
                                                : AppColors.lightTextSecondary)
                                            .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    badge.isUnlocked
                                        ? Icons.emoji_events_rounded
                                        : Icons.lock_outline_rounded,
                                    color: badge.isUnlocked
                                        ? AppColors.accent
                                        : (isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.lightTextSecondary),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        badge.title,
                                        style: textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        badge.description,
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
