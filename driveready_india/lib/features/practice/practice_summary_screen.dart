import 'package:flutter/material.dart';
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
import '../../data/models/practice_models.dart';

class PracticeSummaryScreen extends StatelessWidget {
  const PracticeSummaryScreen({super.key, required this.result});

  final PracticeSessionResult result;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int scorePct = result.scorePercent.round();
    final List<String> incorrectIds = result.incorrectQuestionIds;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.practiceSummaryTitle)),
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
                  // Hero Score Card
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.cardPaddingLarge,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: AppRadii.borderRadiusLg,
                    ),
                    child: Column(
                      children: <Widget>[
                        StatusBadge(
                          label: result.config.title,
                          tone: StatusBadgeTone.info,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          '$scorePct%',
                          style: AppTypography.tabularMetric(
                            textTheme.displayLarge!.copyWith(
                              color: AppColors.accent,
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
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            _SummaryPill(
                              label: l10n.correctCountLabel,
                              value: '${result.correctCount}',
                              color: AppColors.accent,
                            ),
                            _SummaryPill(
                              label: l10n.incorrectCountLabel,
                              value: '${result.incorrectCount}',
                              color: const Color(0xFFF87171),
                            ),
                            _SummaryPill(
                              label: l10n.skippedCountLabel,
                              value: '${result.skippedCount}',
                              color: Colors.white70,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Action Buttons
                  if (incorrectIds.isNotEmpty) ...<Widget>[
                    AppButton(
                      label: l10n.retryIncorrectAction(incorrectIds.length),
                      icon: Icons.refresh_rounded,
                      variant: AppButtonVariant.accent,
                      onPressed: () {
                        context.pushReplacement(
                          AppRoutes.practiceSession,
                          extra: PracticeSessionConfig(
                            mode: PracticeMode.wrongNotebook,
                            title: l10n.wrongAnswersSetTitle,
                            questionCount: incorrectIds.length,
                            specificQuestionIds: incorrectIds,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppButton(
                          label: l10n.practiceAgainAction,
                          icon: Icons.replay_rounded,
                          variant: AppButtonVariant.primary,
                          onPressed: () {
                            context.pushReplacement(
                              AppRoutes.practiceSession,
                              extra: result.config,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppButton(
                          label: l10n.backToPracticeAction,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => context.pop(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Detailed Question Review
                  SectionHeader(title: l10n.answerReviewTitle),
                  const SizedBox(height: AppSpacing.xs),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: result.outcomes.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (BuildContext context, int index) {
                      final PracticeAnswerOutcome item = result.outcomes[index];
                      return AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                StatusBadge(
                                  label: 'Q${index + 1}',
                                  tone: item.isCorrect
                                      ? StatusBadgeTone.success
                                      : (item.isIncorrect
                                            ? StatusBadgeTone.danger
                                            : StatusBadgeTone.neutral),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  item.isCorrect
                                      ? l10n.correctFeedbackTitle
                                      : (item.isIncorrect
                                            ? l10n.incorrectFeedbackTitle
                                            : l10n.skippedCountLabel),
                                  style: textTheme.labelMedium?.copyWith(
                                    color: item.isCorrect
                                        ? AppColors.success
                                        : (item.isIncorrect
                                              ? AppColors.danger
                                              : null),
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
                            Text(
                              item.explanation,
                              style: textTheme.bodySmall,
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
        ),
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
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
