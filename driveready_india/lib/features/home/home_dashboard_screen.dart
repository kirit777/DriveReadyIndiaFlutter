import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/constants/indian_states.dart';
import '../../core/services/app_providers.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/drive_ready_logo.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/dashboard_summary.dart';
import '../../data/models/mock_test_models.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/repositories/mock_test_repository.dart';
import 'widgets/dashboard_cards.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  String _greetingForHour(AppLocalizations l10n, int hour) {
    if (hour < 12) {
      return l10n.greetingMorning;
    }
    if (hour < 17) {
      return l10n.greetingAfternoon;
    }
    return l10n.greetingEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettingsState settings = ref.watch(appSettingsProvider);
    final AsyncValue<DashboardSummary> summaryAsync = ref.watch(
      dashboardSummaryProvider,
    );
    final IndianStateInfo selectedState = IndianRegions.findByCode(
      settings.stateCode,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String greeting = _greetingForHour(l10n, DateTime.now().hour);

    return Scaffold(
      body: SafeArea(
        child: summaryAsync.when(
          loading: () => LoadingStateView(message: l10n.loadingMessage),
          error: (Object error, StackTrace stack) => Center(
            child: Padding(
              padding: AppSpacing.screenPadding,
              child: EmptyStateView(
                title: l10n.emptyStateDefaultTitle,
                subtitle: error.toString(),
                icon: Icons.error_outline_rounded,
                actionLabel: l10n.continueAction,
                onAction: () => ref.invalidate(dashboardSummaryProvider),
              ),
            ),
          ),
          data: (DashboardSummary summary) {
            return RefreshIndicator(
              color: AppColors.accent,
              onRefresh: () async {
                ref.invalidate(dashboardSummaryProvider);
                await ref.read(dashboardSummaryProvider.future);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.xxl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Header Row
                        Row(
                          children: <Widget>[
                            const DriveReadyLogo(size: 46),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    '$greeting, ${summary.userDisplayName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${selectedState.name} (${selectedState.code}) • RTO Prep',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            StatusBadge(
                              label: l10n.offlineReadyBadge,
                              tone: StatusBadgeTone.success,
                              icon: Icons.offline_pin_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Prominent Mock Test Action Card
                        MockTestHeroCard(
                          stateName: selectedState.name,
                          stateCode: selectedState.code,
                          onStartMockTest: () => context.go(AppRoutes.mockTest),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Daily Learning Goal & Streak
                        DailyGoalCard(
                          todayDone: summary.todayQuestionsAnswered,
                          dailyGoal: summary.dailyGoal,
                          streakDays: summary.streakDays,
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        // Daily Challenge & Quick Revision Shortcuts
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: QuickShortcutTile(
                                title: l10n.dailyChallengeTitle,
                                subtitle: l10n.startDailyChallengeAction,
                                icon: Icons.bolt_rounded,
                                iconColor: AppColors.warning,
                                onTap: () =>
                                    context.push(AppRoutes.dailyChallenge),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: QuickShortcutTile(
                                title: l10n.quickRevisionTitle,
                                subtitle: l10n.preExamModeTitle,
                                icon: Icons.auto_awesome_rounded,
                                iconColor: AppColors.accent,
                                onTap: () =>
                                    context.push(AppRoutes.quickRevision),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Continue Learning / Recommended Next Learning Activity
                        SectionHeader(
                          title: summary.continueTopic != null
                              ? l10n.continueLearningTitle
                              : l10n.recommendedNextTitle,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        if (summary.continueTopic != null)
                          _ContinueTopicCard(
                            topic: summary.continueTopic!,
                            actionLabel: l10n.continueAction,
                            onTap: () => context.go(AppRoutes.learn),
                          )
                        else
                          AppCard(
                            padding: AppSpacing.cardPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: AppColors.accent.withValues(
                                          alpha: 0.14,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.sm,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.traffic_rounded,
                                        color: AppColors.accent,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            l10n.recommendedNewUserTitle,
                                            style: textTheme.titleSmall,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            l10n.recommendedNewUserSubtitle,
                                            style: textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.md),
                                AppButton(
                                  label: l10n.startLearningAction,
                                  icon: Icons.menu_book_rounded,
                                  variant: AppButtonVariant.primary,
                                  onPressed: () => context.go(AppRoutes.learn),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: AppSpacing.lg),

                        // Quick Access Shortcuts
                        SectionHeader(title: l10n.quickAccessTitle),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: QuickShortcutTile(
                                title: l10n.quickTrafficSigns,
                                subtitle: l10n.quickTrafficSignsSub,
                                icon: Icons.signpost_rounded,
                                iconColor: AppColors.danger,
                                onTap: () => context.go(AppRoutes.learn),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: QuickShortcutTile(
                                title: l10n.quickPractice,
                                subtitle: l10n.quickPracticeSub,
                                icon: Icons.quiz_rounded,
                                iconColor: AppColors.accent,
                                onTap: () => context.go(AppRoutes.practice),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: QuickShortcutTile(
                                title: l10n.quickMockExam,
                                subtitle: l10n.quickMockExamSub,
                                icon: Icons.assignment_turned_in_rounded,
                                iconColor: AppColors.info,
                                onTap: () => context.go(AppRoutes.mockTest),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: QuickShortcutTile(
                                title: l10n.quickRtoGuide,
                                subtitle: l10n.quickRtoGuideSub,
                                icon: Icons.account_balance_rounded,
                                iconColor: AppColors.warning,
                                onTap: () => context.push(AppRoutes.rtoGuide),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Real Local Progress Metrics
                        SectionHeader(
                          title: l10n.yourProgressTitle,
                          actionLabel: l10n.viewAnalyticsAction,
                          onActionTap: () => context.push(AppRoutes.analytics),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: MetricStatTile(
                                label: l10n.statLearningProgress,
                                value:
                                    '${summary.learningProgressPercent.round()}%',
                                icon: Icons.auto_graph_rounded,
                                accentColor: AppColors.accent,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: MetricStatTile(
                                label: l10n.statQuestionsAttempted,
                                value: '${summary.totalQuestionsAttempted}',
                                icon: Icons.help_outline_rounded,
                                accentColor: AppColors.info,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: MetricStatTile(
                                label: l10n.statAccuracy,
                                value: '${summary.accuracyPercent.round()}%',
                                icon: Icons.track_changes_rounded,
                                accentColor: AppColors.success,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: MetricStatTile(
                                label: l10n.statMockTests,
                                value: '${summary.completedMockTests}',
                                icon: Icons.fact_check_outlined,
                                accentColor: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Latest Test Result
                        SectionHeader(title: l10n.latestTestTitle),
                        const SizedBox(height: AppSpacing.xs),
                        if (summary.latestTest != null)
                          LatestTestResultCard(
                            result: summary.latestTest!,
                            onReviewTap: () async {
                              if (summary.latestTest!.mode == 'mock') {
                                final MockTestAttemptResult? fullResult =
                                    await ref
                                        .read(mockTestRepositoryProvider)
                                        .getAttemptResultById(
                                          attemptId: summary.latestTest!.id,
                                          languageCode: settings.languageCode,
                                        );
                                if (fullResult != null && context.mounted) {
                                  context.push(
                                    AppRoutes.mockTestResult,
                                    extra: fullResult,
                                  );
                                  return;
                                }
                              }
                              if (context.mounted) {
                                context.go(AppRoutes.mockTest);
                              }
                            },
                          )
                        else
                          EmptyStateView(
                            title: l10n.noTestsEmptyTitle,
                            subtitle: l10n.noTestsEmptySubtitle,
                            icon: Icons.assignment_outlined,
                            actionLabel: l10n.startMockTestAction,
                            onAction: () => context.go(AppRoutes.mockTest),
                          ),
                        const SizedBox(height: AppSpacing.lg),

                        // Recent Activities
                        SectionHeader(title: l10n.recentActivityTitle),
                        const SizedBox(height: AppSpacing.xs),
                        if (summary.recentActivities.isEmpty)
                          EmptyStateView(
                            title: l10n.noActivityEmptyTitle,
                            subtitle: l10n.noActivityEmptySubtitle,
                            icon: Icons.history_rounded,
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: summary.recentActivities.length,
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    const SizedBox(height: AppSpacing.xs),
                            itemBuilder: (BuildContext context, int index) {
                              final RecentActivityItem item =
                                  summary.recentActivities[index];
                              return AppCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm + 2,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      switch (item.kind) {
                                        RecentActivityKind.mockTest =>
                                          Icons.assignment_turned_in_rounded,
                                        RecentActivityKind.practiceSession =>
                                          Icons.quiz_rounded,
                                        RecentActivityKind.dailyStudy =>
                                          Icons.menu_book_rounded,
                                      },
                                      color: AppColors.accent,
                                      size: 22,
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            item.title,
                                            style: textTheme.titleSmall,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.subtitle,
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
                        const SizedBox(height: AppSpacing.lg),

                        // Non-affiliation disclaimer
                        Text(
                          l10n.rtoDisclaimer,
                          textAlign: TextAlign.center,
                          style: textTheme.labelSmall,
                        ),
                      ],
                    ),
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

class _ContinueTopicCard extends StatelessWidget {
  const _ContinueTopicCard({
    required this.topic,
    required this.actionLabel,
    required this.onTap,
  });

  final ContinueLearningTopic topic;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double ratio = (topic.progressPercent / 100.0).clamp(0.0, 1.0);

    return AppCard(
      padding: AppSpacing.cardPadding,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              StatusBadge(
                label: topic.category,
                tone: StatusBadgeTone.info,
              ),
              const Spacer(),
              Text(
                '${topic.progressPercent.round()}%',
                style: textTheme.labelLarge?.copyWith(color: AppColors.accent),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(topic.title, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            topic.summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lightSurfaceElevated,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: actionLabel,
            icon: Icons.arrow_forward_rounded,
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}
