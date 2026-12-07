import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/mock_test_models.dart';
import '../../data/models/practice_models.dart';

enum _ResultReviewFilter { all, incorrect, unanswered, correct }

class MockTestResultScreen extends StatefulWidget {
  const MockTestResultScreen({super.key, required this.result});

  final MockTestAttemptResult result;

  @override
  State<MockTestResultScreen> createState() => _MockTestResultScreenState();
}

class _MockTestResultScreenState extends State<MockTestResultScreen> {
  _ResultReviewFilter _reviewFilter = _ResultReviewFilter.all;

  Future<void> _shareSummary(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MockTestAttemptResult r = widget.result;
    final int scorePct = r.scorePercent.round();
    final String statusText = switch (r.passed) {
      true => l10n.passedStatusLabel,
      false => l10n.failedStatusLabel,
      null => l10n.simulationCompletedLabel,
    };

    final String summaryText =
        'DriveReady India – RTO Mock Test Summary (${r.stateName} - ${r.stateCode})\n'
        'Score: ${r.correctCount}/${r.totalQuestions} ($scorePct%) • $statusText\n'
        'Correct: ${r.correctCount} | Incorrect: ${r.incorrectCount} | Unanswered: ${r.unansweredCount}\n'
        'Time Taken: ${_formatTime(r.timeTakenSeconds)}';

    await Clipboard.setData(ClipboardData(text: summaryText));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.resultCopiedNotice),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final MockTestAttemptResult result = widget.result;
    final int scorePct = result.scorePercent.round();
    final bool? passed = result.passed;

    final String statusLabel = switch (passed) {
      true => l10n.passedStatusLabel,
      false => l10n.failedStatusLabel,
      null => l10n.simulationCompletedLabel,
    };

    final StatusBadgeTone statusTone = switch (passed) {
      true => StatusBadgeTone.success,
      false => StatusBadgeTone.danger,
      null => StatusBadgeTone.info,
    };

    final List<String> incorrectQuestionIds = result.questionResults
        .where((MockQuestionResultItem item) => item.isIncorrect)
        .map((MockQuestionResultItem item) => item.questionId)
        .toList();

    final List<MockQuestionResultItem> filteredQuestions =
        result.questionResults.where((MockQuestionResultItem item) {
          return switch (_reviewFilter) {
            _ResultReviewFilter.all => true,
            _ResultReviewFilter.incorrect => item.isIncorrect,
            _ResultReviewFilter.unanswered => !item.isAnswered,
            _ResultReviewFilter.correct => item.isCorrect,
          };
        }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mockResultTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.shareResultAction,
            onPressed: () => _shareSummary(context),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (result.autoSubmittedOnTimeout) ...<Widget>[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      padding: AppSpacing.cardPadding,
                      decoration: BoxDecoration(
                        color: AppColors.warningBackgroundLight,
                        borderRadius: AppRadii.borderRadiusMd,
                        border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.timer_off_outlined,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.autoSubmittedNotice,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.lightTextPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Score Hero Card
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.cardPaddingLarge,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: AppRadii.borderRadiusLg,
                    ),
                    child: Column(
                      children: <Widget>[
                        StatusBadge(label: statusLabel, tone: statusTone),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          '$scorePct%',
                          style: AppTypography.tabularMetric(
                            textTheme.displayLarge!.copyWith(
                              color: passed == false
                                  ? const Color(0xFFF87171)
                                  : AppColors.accent,
                              fontSize: 44,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${result.correctCount} / ${result.totalQuestions} ${l10n.correctCountLabel}',
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l10n.timeTakenLabel}: ${_formatTime(result.timeTakenSeconds)}',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            _ResultMetricPill(
                              label: l10n.correctCountLabel,
                              value: '${result.correctCount}',
                              color: AppColors.accent,
                            ),
                            _ResultMetricPill(
                              label: l10n.incorrectCountLabel,
                              value: '${result.incorrectCount}',
                              color: const Color(0xFFF87171),
                            ),
                            _ResultMetricPill(
                              label: l10n.unansweredLegend,
                              value: '${result.unansweredCount}',
                              color: Colors.white70,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Retry Incorrect Action (if any incorrect answers)
                  if (incorrectQuestionIds.isNotEmpty) ...<Widget>[
                    AppButton(
                      label: l10n.retryIncorrectAction(
                        incorrectQuestionIds.length,
                      ),
                      icon: Icons.refresh_rounded,
                      variant: AppButtonVariant.accent,
                      onPressed: () {
                        context.push(
                          AppRoutes.practiceSession,
                          extra: PracticeSessionConfig(
                            mode: PracticeMode.wrongNotebook,
                            title: l10n.wrongAnswersSetTitle,
                            questionCount: incorrectQuestionIds.length,
                            specificQuestionIds: incorrectQuestionIds,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],

                  // Retake & Share Row
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppButton(
                          label: l10n.takeAnotherMockAction,
                          icon: Icons.replay_rounded,
                          variant: AppButtonVariant.primary,
                          onPressed: () {
                            context.pushReplacement(
                              AppRoutes.mockTestExam,
                              extra: MockTestConfig(
                                stateCode: result.stateCode,
                                stateName: result.stateName,
                                questionCount: result.totalQuestions,
                                durationMinutes:
                                    (result.durationLimitSeconds ~/ 60).clamp(
                                      1,
                                      60,
                                    ),
                                passingPercent: result.passingPercent,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppButton(
                          label: l10n.shareResultAction,
                          icon: Icons.share_outlined,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => _shareSummary(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Topic-Wise Performance Breakdown
                  if (result.topicBreakdown.isNotEmpty) ...<Widget>[
                    SectionHeader(title: l10n.topicPerformanceTitle),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        children: result.topicBreakdown.map((
                          TopicPerformanceStat stat,
                        ) {
                          final double ratio = (stat.accuracyPercent / 100.0)
                              .clamp(0.0, 1.0);
                          final int pct = stat.accuracyPercent.round();
                          final Color barColor = pct >= 70
                              ? AppColors.accent
                              : (pct >= 40
                                    ? AppColors.warning
                                    : AppColors.danger);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        stat.topicTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleSmall,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      '${stat.correct}/${stat.total} ($pct%)',
                                      style: AppTypography.tabularMetric(
                                        textTheme.labelMedium!.copyWith(
                                          color: barColor,
                                        ),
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
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      barColor,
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
                  ],

                  // Filterable Detailed Answer Review
                  SectionHeader(title: l10n.answerReviewTitle),
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: <Widget>[
                        _buildReviewChip(
                          context,
                          label: '${l10n.filterAll} (${result.totalQuestions})',
                          value: _ResultReviewFilter.all,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _buildReviewChip(
                          context,
                          label:
                              '${l10n.incorrectCountLabel} (${result.incorrectCount})',
                          value: _ResultReviewFilter.incorrect,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _buildReviewChip(
                          context,
                          label:
                              '${l10n.unansweredLegend} (${result.unansweredCount})',
                          value: _ResultReviewFilter.unanswered,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _buildReviewChip(
                          context,
                          label:
                              '${l10n.correctCountLabel} (${result.correctCount})',
                          value: _ResultReviewFilter.correct,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredQuestions.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (BuildContext context, int index) {
                      final MockQuestionResultItem item =
                          filteredQuestions[index];
                      return AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                StatusBadge(
                                  label: 'Q${item.questionIndex + 1}',
                                  tone: item.isCorrect
                                      ? StatusBadgeTone.success
                                      : (item.isIncorrect
                                            ? StatusBadgeTone.danger
                                            : StatusBadgeTone.neutral),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    item.topicTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              item.questionText,
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${l10n.correctFeedbackTitle}: ${item.options[item.correctIndex]}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (item.isIncorrect &&
                                item.selectedIndex != null) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                'Your answer: ${item.options[item.selectedIndex!]}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.xs),
                            Text(item.explanation, style: textTheme.bodySmall),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReviewChip(
    BuildContext context, {
    required String label,
    required _ResultReviewFilter value,
  }) {
    final bool selected = _reviewFilter == value;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        setState(() {
          _reviewFilter = value;
        });
      },
      selectedColor: isDark ? AppColors.accentDarkSoft : AppColors.accentSoft,
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: selected ? AppColors.accent : null,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
      ),
      side: BorderSide(
        color: selected
            ? AppColors.accent
            : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    final int mins = totalSeconds ~/ 60;
    final int secs = totalSeconds % 60;
    return '${mins}m ${secs.toString().padLeft(2, '0')}s';
  }
}

class _ResultMetricPill extends StatelessWidget {
  const _ResultMetricPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      children: <Widget>[
        Text(
          value,
          style: AppTypography.tabularMetric(
            textTheme.titleLarge!.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(color: Colors.white70),
        ),
      ],
    );
  }
}
