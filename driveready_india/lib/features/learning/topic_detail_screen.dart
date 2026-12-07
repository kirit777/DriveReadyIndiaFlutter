import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/services/app_providers.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/speak_text_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/learning_models.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/repositories/learning_repository.dart';
import '../traffic_signs/widgets/indian_traffic_sign_widget.dart';

class TopicDetailScreen extends ConsumerStatefulWidget {
  const TopicDetailScreen({super.key, required this.topicId});

  final String topicId;

  @override
  ConsumerState<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends ConsumerState<TopicDetailScreen> {
  final Set<String> _revealedQuestionIds = <String>{};
  bool _isUpdatingCompletion = false;

  Future<void> _toggleCompletion(LearningTopicItem topic) async {
    if (_isUpdatingCompletion) {
      return;
    }
    setState(() {
      _isUpdatingCompletion = true;
    });
    final LearningRepository repo = ref.read(learningRepositoryProvider);
    await repo.setTopicCompleted(
      topicId: topic.id,
      completed: !topic.isCompleted,
    );
    ref.invalidate(dashboardSummaryProvider);
    await ref.refresh(learningTopicsProvider.future).whenComplete(() {});
    if (mounted) {
      setState(() {
        _isUpdatingCompletion = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettingsState settings = ref.watch(appSettingsProvider);
    final AsyncValue<List<LearningTopicItem>> topicsAsync = ref.watch(
      learningTopicsProvider,
    );
    final AsyncValue<List<TrafficSignItem>> signsAsync = ref.watch(
      trafficSignsProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.learningCentreTitle)),
      body: SafeArea(
        child: topicsAsync.when(
          loading: () => LoadingStateView(message: l10n.loadingMessage),
          error: (Object err, StackTrace st) => Center(
            child: EmptyStateView(
              title: l10n.emptyStateDefaultTitle,
              subtitle: err.toString(),
            ),
          ),
          data: (List<LearningTopicItem> topics) {
            final LearningTopicItem? topic = topics
                .cast<LearningTopicItem?>()
                .firstWhere(
                  (LearningTopicItem? t) => t?.id == widget.topicId,
                  orElse: () => null,
                );
            if (topic == null) {
              return Center(
                child: EmptyStateView(
                  title: l10n.noMatchingTopicsTitle,
                  subtitle: l10n.noMatchingTopicsSubtitle,
                ),
              );
            }

            final List<TrafficSignItem> allSigns =
                signsAsync.value ?? <TrafficSignItem>[];
            final List<TrafficSignItem> relatedSigns = allSigns
                .where(
                  (TrafficSignItem s) => topic.relatedSignIds.contains(s.id),
                )
                .toList();

            return Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: AppSpacing.screenPadding,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                StatusBadge(
                                  label: topic.category,
                                  tone: StatusBadgeTone.info,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                if (topic.isCompleted)
                                  StatusBadge(
                                    label: l10n.lessonCompletedBadge,
                                    tone: StatusBadgeTone.success,
                                    icon: Icons.check_circle_rounded,
                                  ),
                                const Spacer(),
                                SpeakTextButton(
                                  textToRead: '${topic.title}. ${topic.explanation}',
                                  compact: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(topic.title, style: textTheme.headlineMedium),
                            const SizedBox(height: AppSpacing.xs),
                            Text(topic.summary, style: textTheme.bodySmall),
                            const SizedBox(height: AppSpacing.md),

                            if (relatedSigns.isNotEmpty) ...<Widget>[
                              AppCard(
                                padding: AppSpacing.cardPadding,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: relatedSigns.map((
                                    TrafficSignItem sign,
                                  ) {
                                    return Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        IndianTrafficSignWidget(
                                          signId: sign.id,
                                          category: sign.category,
                                          size: 56,
                                        ),
                                        const SizedBox(height: 6),
                                        SizedBox(
                                          width: 72,
                                          child: Text(
                                            sign.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: textTheme.labelSmall,
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],

                            // Explanation Card
                            AppCard(
                              padding: AppSpacing.cardPaddingLarge,
                              child: Text(
                                topic.explanation,
                                style: textTheme.bodyLarge,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),

                            // Practical Examples
                            SectionHeader(title: l10n.examplesSectionTitle),
                            const SizedBox(height: AppSpacing.xs),
                            AppCard(
                              padding: AppSpacing.cardPadding,
                              child: Column(
                                children: topic.examples.map((String example) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        const Padding(
                                          padding: EdgeInsets.only(top: 3),
                                          child: Icon(
                                            Icons.check_circle_outline_rounded,
                                            size: 18,
                                            color: AppColors.accent,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.xs),
                                        Expanded(
                                          child: Text(
                                            example,
                                            style: textTheme.bodyMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),

                            // Important Exam Note
                            Container(
                              width: double.infinity,
                              padding: AppSpacing.cardPadding,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.warningBackgroundDark
                                    : AppColors.warningBackgroundLight,
                                borderRadius: AppRadii.borderRadiusMd,
                                border: Border.all(
                                  color: AppColors.warning.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: AppColors.warning,
                                    size: 22,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          l10n.importantRuleTitle,
                                          style: textTheme.titleSmall?.copyWith(
                                            color: AppColors.warning,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          topic.importantNote,
                                          style: textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),

                            // Related Questions
                            SectionHeader(title: l10n.relatedQuestionsTitle),
                            const SizedBox(height: AppSpacing.xs),
                            FutureBuilder<List<StudyQuestionItem>>(
                              future: ref
                                  .read(learningRepositoryProvider)
                                  .getQuestionsForTopic(
                                    topicId: topic.id,
                                    languageCode: settings.languageCode,
                                  ),
                              builder: (
                                BuildContext context,
                                AsyncSnapshot<List<StudyQuestionItem>> snap,
                              ) {
                                final List<StudyQuestionItem> questions =
                                    snap.data ?? <StudyQuestionItem>[];
                                if (questions.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                return Column(
                                  children: questions.map((
                                    StudyQuestionItem q,
                                  ) {
                                    final bool revealed = _revealedQuestionIds
                                        .contains(q.id);
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.sm,
                                      ),
                                      child: AppCard(
                                        padding: AppSpacing.cardPadding,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              q.questionText,
                                              style: textTheme.titleSmall,
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.xs,
                                            ),
                                            ...List<Widget>.generate(
                                              q.options.length,
                                              (int idx) {
                                                final bool isCorrect =
                                                    revealed &&
                                                    idx == q.correctIndex;
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        bottom: 4,
                                                      ),
                                                  child: Row(
                                                    children: <Widget>[
                                                      Icon(
                                                        isCorrect
                                                            ? Icons
                                                                  .check_circle_rounded
                                                            : Icons
                                                                  .radio_button_unchecked_rounded,
                                                        size: 16,
                                                        color: isCorrect
                                                            ? AppColors.accent
                                                            : AppColors
                                                                  .lightTextSecondary,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          q.options[idx],
                                                          style: textTheme
                                                              .bodySmall
                                                              ?.copyWith(
                                                                fontWeight:
                                                                    isCorrect
                                                                    ? FontWeight
                                                                          .w700
                                                                    : FontWeight
                                                                          .w400,
                                                                color: isCorrect
                                                                    ? AppColors
                                                                          .accent
                                                                    : null,
                                                              ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                            if (revealed) ...<Widget>[
                                              const SizedBox(
                                                height: AppSpacing.xs,
                                              ),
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
                                                      _revealedQuestionIds
                                                          .remove(q.id);
                                                    } else {
                                                      _revealedQuestionIds.add(
                                                        q.id,
                                                      );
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
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    border: Border(
                      top: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: AppButton(
                      label: topic.isCompleted
                          ? l10n.lessonCompletedBadge
                          : l10n.markLessonCompleted,
                      icon: topic.isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      variant: topic.isCompleted
                          ? AppButtonVariant.secondary
                          : AppButtonVariant.accent,
                      isLoading: _isUpdatingCompletion,
                      onPressed: () => _toggleCompletion(topic),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
