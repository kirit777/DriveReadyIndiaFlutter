import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/learning_models.dart';
import '../../data/models/practice_models.dart';
import '../../data/models/revision_models.dart';
import '../../data/repositories/revision_repository.dart';

class QuickRevisionScreen extends ConsumerStatefulWidget {
  const QuickRevisionScreen({super.key});

  @override
  ConsumerState<QuickRevisionScreen> createState() =>
      _QuickRevisionScreenState();
}

class _QuickRevisionScreenState extends ConsumerState<QuickRevisionScreen> {
  final Set<String> _revealedIds = <String>{};

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<QuickRevisionBundle> bundleAsync = ref.watch(
      quickRevisionBundleProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.quickRevisionTitle)),
      body: SafeArea(
        child: bundleAsync.when(
          loading: () => LoadingStateView(message: l10n.loadingMessage),
          error: (Object err, StackTrace st) => Center(
            child: EmptyStateView(
              title: l10n.emptyStateDefaultTitle,
              subtitle: err.toString(),
            ),
          ),
          data: (QuickRevisionBundle bundle) {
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
                      // Pre-Exam Readiness Drill Hero Card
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
                            Text(
                              l10n.preExamModeTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.preExamModeSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppButton(
                              label: l10n.startPreExamDrillAction,
                              icon: Icons.play_arrow_rounded,
                              variant: AppButtonVariant.accent,
                              onPressed: () {
                                context.push(
                                  AppRoutes.practiceSession,
                                  extra: PracticeSessionConfig(
                                    mode: PracticeMode.random,
                                    title: l10n.preExamModeTitle,
                                    questionCount: 10,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: AppButton(
                                    label: l10n.quick5DrillAction,
                                    icon: Icons.bolt_rounded,
                                    variant: AppButtonVariant.secondary,
                                    onPressed: () {
                                      context.push(
                                        AppRoutes.practiceSession,
                                        extra: PracticeSessionConfig(
                                          mode: PracticeMode.random,
                                          title: l10n.quick5DrillAction,
                                          questionCount: 5,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: AppButton(
                                    label: l10n.flashcardModeTitle,
                                    icon: Icons.style_rounded,
                                    variant: AppButtonVariant.secondary,
                                    onPressed: () =>
                                        context.push(AppRoutes.signFlashcards),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Essential Traffic Rules
                      SectionHeader(title: l10n.goldenTrafficRulesTitle),
                      const SizedBox(height: AppSpacing.xs),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: bundle.trafficRules.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (BuildContext context, int index) {
                          final QuickRevisionRuleItem item =
                              bundle.trafficRules[index];
                          return AppCard(
                            padding: AppSpacing.cardPadding,
                            onTap: () => context.push(
                              '/learn/topic/${item.topicId}',
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(item.title, style: textTheme.titleSmall),
                                const SizedBox(height: 4),
                                Text(
                                  item.goldenRule,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Key Road Safety Rules
                      SectionHeader(title: l10n.roadSafetyRulesTitle),
                      const SizedBox(height: AppSpacing.xs),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: bundle.safetyRules.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (BuildContext context, int index) {
                          final QuickRevisionRuleItem item =
                              bundle.safetyRules[index];
                          return AppCard(
                            padding: AppSpacing.cardPadding,
                            onTap: () => context.push(
                              '/learn/topic/${item.topicId}',
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(item.title, style: textTheme.titleSmall),
                                const SizedBox(height: 4),
                                Text(
                                  item.goldenRule,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Frequently Practised Questions
                      SectionHeader(title: l10n.frequentlyPractisedTitle),
                      const SizedBox(height: AppSpacing.xs),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: bundle.frequentlyPractisedQuestions.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (BuildContext context, int index) {
                          final SavedQuestionItem entry =
                              bundle.frequentlyPractisedQuestions[index];
                          final StudyQuestionItem q = entry.question;
                          final bool revealed = _revealedIds.contains(q.id);
                          return AppCard(
                            padding: AppSpacing.cardPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        entry.topicTitle,
                                        style: textTheme.labelSmall,
                                      ),
                                    ),
                                    if (entry.attempts > 0)
                                      StatusBadge(
                                        label: '${entry.attempts}x',
                                        tone: StatusBadgeTone.info,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  q.questionText,
                                  style: textTheme.titleSmall,
                                ),
                                if (revealed) ...<Widget>[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '${l10n.correctFeedbackTitle}: ${q.options[q.correctIndex]}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    q.explanation,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () {
                                      setState(() {
                                        if (revealed) {
                                          _revealedIds.remove(q.id);
                                        } else {
                                          _revealedIds.add(q.id);
                                        }
                                      });
                                    },
                                    child: Text(
                                      revealed
                                          ? l10n.hideAnswerAction
                                          : l10n.revealAnswerAction,
                                    ),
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
