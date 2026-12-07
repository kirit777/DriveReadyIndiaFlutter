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
import '../../data/repositories/practice_repository.dart';

class PracticeHubScreen extends ConsumerStatefulWidget {
  const PracticeHubScreen({super.key});

  @override
  ConsumerState<PracticeHubScreen> createState() => _PracticeHubScreenState();
}

class _PracticeHubScreenState extends ConsumerState<PracticeHubScreen> {
  int _selectedCount = 10;

  static const List<int> _sessionCounts = <int>[5, 10, 15, 25];

  void _startSession(PracticeSessionConfig config) {
    context.push(AppRoutes.practiceSession, extra: config);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<PracticeHubOverview> hubAsync = ref.watch(
      practiceHubOverviewProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.practiceCentreTitle),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Center(
              child: StatusBadge(
                label: l10n.offlineReadyBadge,
                tone: StatusBadgeTone.success,
                icon: Icons.offline_pin_rounded,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: hubAsync.when(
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
          data: (PracticeHubOverview overview) {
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
                      // Configurable Random Practice Card
                      Container(
                        width: double.infinity,
                        padding: AppSpacing.cardPaddingLarge,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: AppRadii.borderRadiusLg,
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.25),
                          ),
                        ),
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
                                      alpha: 0.16,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.sm,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.shuffle_rounded,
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
                                        l10n.randomPracticeTitle,
                                        style: textTheme.titleMedium?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        l10n.randomPracticeSubtitle,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.questionCountLabel,
                              style: textTheme.labelSmall?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: _sessionCounts.map((int count) {
                                final bool selected = _selectedCount == count;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text('$count Qs'),
                                    selected: selected,
                                    onSelected: (_) {
                                      setState(() {
                                        _selectedCount = count;
                                      });
                                    },
                                    selectedColor: AppColors.accent,
                                    backgroundColor:
                                        AppColors.primaryLightVariant,
                                    labelStyle: textTheme.labelMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    side: BorderSide(
                                      color: selected
                                          ? AppColors.accent
                                          : Colors.white24,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppButton(
                              label: l10n.startRandomPracticeAction,
                              icon: Icons.play_arrow_rounded,
                              variant: AppButtonVariant.accent,
                              onPressed: () => _startSession(
                                PracticeSessionConfig(
                                  mode: PracticeMode.random,
                                  title: l10n.randomPracticeTitle,
                                  questionCount: _selectedCount,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Focused Review Sets (Wrong-Answer Notebook & Bookmarks)
                      SectionHeader(title: l10n.smartRevisionSetsTitle),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppCard(
                              padding: AppSpacing.cardPadding,
                              onTap: () => context.push(
                                '${AppRoutes.bookmarksNotebook}?section=wrong',
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        color: AppColors.danger,
                                        size: 22,
                                      ),
                                      StatusBadge(
                                        label:
                                            '${overview.wrongNotebookCount}',
                                        tone: overview.wrongNotebookCount > 0
                                            ? StatusBadgeTone.danger
                                            : StatusBadgeTone.neutral,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    l10n.wrongAnswersSetTitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleSmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppCard(
                              padding: AppSpacing.cardPadding,
                              onTap: () => context.push(
                                '${AppRoutes.bookmarksNotebook}?section=questions',
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      const Icon(
                                        Icons.bookmark_rounded,
                                        color: AppColors.warning,
                                        size: 22,
                                      ),
                                      StatusBadge(
                                        label: '${overview.bookmarkedCount}',
                                        tone: overview.bookmarkedCount > 0
                                            ? StatusBadgeTone.warning
                                            : StatusBadgeTone.neutral,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    l10n.bookmarkedSetTitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleSmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Topic-Wise Practice List
                      SectionHeader(title: l10n.topicWisePracticeTitle),
                      const SizedBox(height: AppSpacing.xs),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: overview.topics.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (BuildContext context, int index) {
                          final TopicPracticeSummary topic =
                              overview.topics[index];
                          final double ratio = topic.totalQuestions > 0
                              ? (topic.masteredQuestions / topic.totalQuestions)
                                    .clamp(0.0, 1.0)
                              : 0.0;
                          return AppCard(
                            padding: AppSpacing.cardPadding,
                            onTap: topic.totalQuestions > 0
                                ? () => _startSession(
                                    PracticeSessionConfig(
                                      mode: PracticeMode.topic,
                                      topicId: topic.topicId,
                                      title: topic.title,
                                      questionCount: topic.totalQuestions,
                                    ),
                                  )
                                : null,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        topic.title,
                                        style: textTheme.titleSmall,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    StatusBadge(
                                      label:
                                          '${topic.masteredQuestions}/${topic.totalQuestions}',
                                      tone:
                                          topic.masteredQuestions ==
                                                  topic.totalQuestions &&
                                              topic.totalQuestions > 0
                                          ? StatusBadgeTone.success
                                          : StatusBadgeTone.info,
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.pill,
                                  ),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 5,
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
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Recent Practice Sessions History
                      SectionHeader(title: l10n.recentPracticeHistoryTitle),
                      const SizedBox(height: AppSpacing.xs),
                      if (overview.recentSessions.isEmpty)
                        EmptyStateView(
                          title: l10n.noPracticeHistoryTitle,
                          subtitle: l10n.noPracticeHistorySubtitle,
                          icon: Icons.quiz_outlined,
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: overview.recentSessions.length,
                          separatorBuilder:
                              (BuildContext context, int index) =>
                                  const SizedBox(height: AppSpacing.xs),
                          itemBuilder: (BuildContext context, int index) {
                            final PracticeHistoryItem item =
                                overview.recentSessions[index];
                            final int pct = item.scorePercent.round();
                            return AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm + 2,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 46,
                                    height: 46,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.accent.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$pct%',
                                      style: AppTypography.tabularMetric(
                                        textTheme.titleSmall!.copyWith(
                                          color: AppColors.accent,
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
                                          '${item.correctCount} of ${item.totalQuestions} correct',
                                          style: textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Duration: ${_formatSeconds(item.timeTakenSeconds)}',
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

  String _formatSeconds(int totalSeconds) {
    final int mins = totalSeconds ~/ 60;
    final int secs = totalSeconds % 60;
    return '${mins}m ${secs.toString().padLeft(2, '0')}s';
  }
}
