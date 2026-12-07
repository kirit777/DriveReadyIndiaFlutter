import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/services/app_providers.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/analytics_models.dart';
import '../../data/models/mock_test_models.dart';
import '../../data/models/practice_models.dart';
import '../../data/repositories/analytics_repository.dart';
import '../../data/repositories/mock_test_repository.dart';
import 'widgets/analytics_charts.dart';

class ProgressAnalyticsScreen extends ConsumerWidget {
  const ProgressAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettingsState settings = ref.watch(appSettingsProvider);
    final AsyncValue<AnalyticsOverview> overviewAsync = ref.watch(
      analyticsOverviewProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyticsScreenTitle)),
      body: SafeArea(
        child: overviewAsync.when(
          loading: () => LoadingStateView(message: l10n.loadingMessage),
          error: (Object err, StackTrace st) => Center(
            child: Padding(
              padding: AppSpacing.screenPadding,
              child: EmptyStateView(
                title: l10n.emptyStateDefaultTitle,
                subtitle: err.toString(),
              ),
            ),
          ),
          data: (AnalyticsOverview overview) {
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
                      // Top 2x2 Summary KPI Grid
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _AnalyticsKpiCard(
                              label: l10n.totalTestsAttemptedLabel,
                              value: '${overview.totalTestsAttempted}',
                              sublabel:
                                  '${overview.mockTestsAttempted} Mock • ${overview.practiceSessionsAttempted} Practice',
                              icon: Icons.assignment_turned_in_rounded,
                              accent: AppColors.info,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _AnalyticsKpiCard(
                              label: l10n.averageMockScoreLabel,
                              value:
                                  '${overview.averageMockScorePercent.round()}%',
                              sublabel: l10n.dayStreakLabel(
                                overview.streakDays,
                              ),
                              icon: Icons.trending_up_rounded,
                              accent: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _AnalyticsKpiCard(
                              label: l10n.statAccuracy,
                              value:
                                  '${overview.overallAccuracyPercent.round()}%',
                              sublabel:
                                  '${overview.totalQuestionsAttempted} Qs attempted',
                              icon: Icons.track_changes_rounded,
                              accent: AppColors.success,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _AnalyticsKpiCard(
                              label: l10n.statLearningProgress,
                              value:
                                  '${overview.learningCompletionPercent.round()}%',
                              sublabel:
                                  '${overview.completedTopics}/${overview.totalTopics} lessons',
                              icon: Icons.menu_book_rounded,
                              accent: AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Mock Test Score Trend Chart
                      SectionHeader(title: l10n.performanceTrendTitle),
                      const SizedBox(height: AppSpacing.xs),
                      if (overview.scoreTrends.isEmpty)
                        EmptyStateView(
                          title: l10n.noTestsEmptyTitle,
                          subtitle: l10n.noTestsEmptySubtitle,
                          icon: Icons.show_chart_rounded,
                        )
                      else
                        AppCard(
                          padding: AppSpacing.cardPadding,
                          child: PerformanceTrendChart(
                            points: overview.scoreTrends,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.lg),

                      // Last 7 Days Daily Activity Chart
                      SectionHeader(title: l10n.dailyActivityChartTitle),
                      const SizedBox(height: AppSpacing.xs),
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: DailyActivityBarChart(
                          days: overview.last7DaysActivity,
                          dailyGoal: overview.dailyGoal,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Weak Topics Section
                      SectionHeader(title: l10n.weakTopicsTitle),
                      const SizedBox(height: AppSpacing.xs),
                      if (overview.weakTopics.isEmpty)
                        AppCard(
                          padding: AppSpacing.cardPadding,
                          child: Row(
                            children: <Widget>[
                              const Icon(
                                Icons.verified_rounded,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  l10n.noWeakTopicsNotice,
                                  style: textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: overview.weakTopics.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(height: AppSpacing.xs),
                          itemBuilder: (BuildContext context, int index) {
                            final TopicAccuracyItem weak =
                                overview.weakTopics[index];
                            final int pct = weak.accuracyPercent.round();
                            return AppCard(
                              padding: AppSpacing.cardPadding,
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          weak.title,
                                          style: textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${weak.correctQuestions}/${weak.attemptedQuestions} correct ($pct%)',
                                          style: textTheme.bodySmall?.copyWith(
                                            color: AppColors.danger,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {
                                      context.push(
                                        AppRoutes.practiceSession,
                                        extra: PracticeSessionConfig(
                                          mode: PracticeMode.topic,
                                          topicId: weak.topicId,
                                          title: weak.title,
                                          questionCount: weak.totalQuestions,
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.play_arrow_rounded,
                                      size: 18,
                                    ),
                                    label: Text(l10n.practiceWeakTopicAction),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: AppSpacing.lg),

                      // Topic-Wise Accuracy Across All 12 Topics
                      SectionHeader(title: l10n.topicAccuracyTitle),
                      const SizedBox(height: AppSpacing.xs),
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          children: overview.topicAccuracies.map((
                            TopicAccuracyItem item,
                          ) {
                            final double ratio = (item.accuracyPercent / 100.0)
                                .clamp(0.0, 1.0);
                            final int pct = item.accuracyPercent.round();
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.titleSmall,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Text(
                                        item.attemptedQuestions == 0
                                            ? '0/${item.totalQuestions}'
                                            : '${item.correctQuestions}/${item.attemptedQuestions} ($pct%)',
                                        style: AppTypography.tabularMetric(
                                          textTheme.labelSmall!,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.pill,
                                    ),
                                    child: LinearProgressIndicator(
                                      value: ratio,
                                      minHeight: 6,
                                      backgroundColor: isDark
                                          ? AppColors.darkSurfaceElevated
                                          : AppColors.lightSurfaceElevated,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            AppColors.accent,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Complete Test History
                      SectionHeader(title: l10n.testHistoryTitle),
                      const SizedBox(height: AppSpacing.xs),
                      if (overview.testHistory.isEmpty)
                        EmptyStateView(
                          title: l10n.noActivityEmptyTitle,
                          subtitle: l10n.noActivityEmptySubtitle,
                          icon: Icons.history_rounded,
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: overview.testHistory.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(height: AppSpacing.xs),
                          itemBuilder: (BuildContext context, int index) {
                            final TestHistoryEntry entry =
                                overview.testHistory[index];
                            final int pct = entry.scorePercent.round();
                            final bool isMock = entry.mode == 'mock';
                            return AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm + 2,
                              ),
                              onTap: isMock
                                  ? () async {
                                      final MockTestAttemptResult? fullResult =
                                          await ref
                                              .read(mockTestRepositoryProvider)
                                              .getAttemptResultById(
                                                attemptId: entry.id,
                                                languageCode:
                                                    settings.languageCode,
                                              );
                                      if (fullResult != null &&
                                          context.mounted) {
                                        context.push(
                                          AppRoutes.mockTestResult,
                                          extra: fullResult,
                                        );
                                      }
                                    }
                                  : null,
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 48,
                                    height: 48,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color:
                                          (entry.passed == false
                                                  ? AppColors.danger
                                                  : AppColors.accent)
                                              .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$pct%',
                                      style: AppTypography.tabularMetric(
                                        textTheme.titleSmall!.copyWith(
                                          color: entry.passed == false
                                              ? AppColors.danger
                                              : AppColors.accent,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          isMock
                                              ? 'RTO Mock Test (${entry.stateCode})'
                                              : 'Practice Session',
                                          style: textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${entry.correctCount}/${entry.totalQuestions} correct',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (entry.passed != null)
                                    StatusBadge(
                                      label: entry.passed! ? 'PASS' : 'RETRY',
                                      tone: entry.passed!
                                          ? StatusBadgeTone.success
                                          : StatusBadgeTone.warning,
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

class _AnalyticsKpiCard extends StatelessWidget {
  const _AnalyticsKpiCard({
    required this.label,
    required this.value,
    required this.sublabel,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final String sublabel;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: accent),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: AppTypography.tabularMetric(textTheme.headlineSmall!),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: 2),
          Text(
            sublabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
