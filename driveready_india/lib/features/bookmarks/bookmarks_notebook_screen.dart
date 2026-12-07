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
import '../../core/widgets/status_badge.dart';
import '../../data/models/learning_models.dart';
import '../../data/models/practice_models.dart';
import '../../data/models/revision_models.dart';
import '../../data/repositories/learning_repository.dart';
import '../../data/repositories/practice_repository.dart';
import '../../data/repositories/revision_repository.dart';
import '../traffic_signs/widgets/indian_traffic_sign_widget.dart';

class BookmarksNotebookScreen extends ConsumerStatefulWidget {
  const BookmarksNotebookScreen({super.key, this.initialSection = 'wrong'});

  final String initialSection;

  @override
  ConsumerState<BookmarksNotebookScreen> createState() =>
      _BookmarksNotebookScreenState();
}

class _BookmarksNotebookScreenState
    extends ConsumerState<BookmarksNotebookScreen> {
  late String _activeSection;

  @override
  void initState() {
    super.initState();
    _activeSection = widget.initialSection;
  }

  Future<void> _removeWrongQuestion(String questionId) async {
    await ref
        .read(revisionRepositoryProvider)
        .removeFromWrongNotebook(questionId);
    ref.invalidate(savedNotebookProvider);
    ref.invalidate(practiceHubOverviewProvider);
  }

  Future<void> _unbookmarkQuestion(String questionId) async {
    await ref
        .read(practiceRepositoryProvider)
        .toggleQuestionBookmark(questionId: questionId, isBookmarked: false);
    ref.invalidate(savedNotebookProvider);
    ref.invalidate(practiceHubOverviewProvider);
  }

  Future<void> _unbookmarkSign(String signId) async {
    await ref
        .read(learningRepositoryProvider)
        .toggleSignBookmark(signId: signId, isBookmarked: false);
    ref.invalidate(savedNotebookProvider);
    ref.invalidate(trafficSignsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<SavedNotebookData> dataAsync = ref.watch(
      savedNotebookProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookmarksNotebookTitle)),
      body: SafeArea(
        child: dataAsync.when(
          loading: () => LoadingStateView(message: l10n.loadingMessage),
          error: (Object err, StackTrace st) => Center(
            child: EmptyStateView(
              title: l10n.emptyStateDefaultTitle,
              subtitle: err.toString(),
            ),
          ),
          data: (SavedNotebookData notebook) {
            final List<({String key, String label})> tabs =
                <({String key, String label})>[
                  (
                    key: 'wrong',
                    label:
                        '${l10n.wrongAnswersSetTitle} (${notebook.wrongQuestions.length})',
                  ),
                  (
                    key: 'questions',
                    label:
                        '${l10n.bookmarkedSetTitle} (${notebook.bookmarkedQuestions.length})',
                  ),
                  (
                    key: 'signs',
                    label:
                        '${l10n.savedSignsTabLabel} (${notebook.savedSigns.length})',
                  ),
                ];

            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: tabs.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(width: AppSpacing.xs),
                      itemBuilder: (BuildContext context, int index) {
                        final ({String key, String label}) tab = tabs[index];
                        final bool selected = _activeSection == tab.key;
                        return ChoiceChip(
                          label: Text(tab.label),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _activeSection = tab.key;
                            });
                          },
                          selectedColor: isDark
                              ? AppColors.accentDarkSoft
                              : AppColors.accentSoft,
                          labelStyle: textTheme.labelMedium?.copyWith(
                            color: selected ? AppColors.accent : null,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                          side: BorderSide(
                            color: selected
                                ? AppColors.accent
                                : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      AppSpacing.xxl,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: switch (_activeSection) {
                          'questions' => _buildQuestionsList(
                            context,
                            items: notebook.bookmarkedQuestions,
                            isWrongTab: false,
                            emptyTitle: l10n.noBookmarkedQuestionsTitle,
                            emptySubtitle: l10n.noBookmarkedQuestionsSubtitle,
                          ),
                          'signs' => _buildSignsList(
                            context,
                            signs: notebook.savedSigns,
                            emptyTitle: l10n.noSavedSignsTitle,
                            emptySubtitle: l10n.noSavedSignsSubtitle,
                          ),
                          _ => _buildQuestionsList(
                            context,
                            items: notebook.wrongQuestions,
                            isWrongTab: true,
                            emptyTitle: l10n.noWrongQuestionsTitle,
                            emptySubtitle: l10n.noWrongQuestionsSubtitle,
                          ),
                        },
                      ),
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

  Widget _buildQuestionsList(
    BuildContext context, {
    required List<SavedQuestionItem> items,
    required bool isWrongTab,
    required String emptyTitle,
    required String emptySubtitle,
  }) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: EmptyStateView(
          title: emptyTitle,
          subtitle: emptySubtitle,
          icon: isWrongTab
              ? Icons.check_circle_outline_rounded
              : Icons.bookmark_border_rounded,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppButton(
          label: l10n.practiceAllAction(items.length),
          icon: Icons.play_arrow_rounded,
          variant: AppButtonVariant.accent,
          onPressed: () {
            context.push(
              AppRoutes.practiceSession,
              extra: PracticeSessionConfig(
                mode: isWrongTab
                    ? PracticeMode.wrongNotebook
                    : PracticeMode.bookmarked,
                title: isWrongTab
                    ? l10n.wrongAnswersSetTitle
                    : l10n.bookmarkedSetTitle,
                questionCount: items.length,
                specificQuestionIds: items
                    .map((SavedQuestionItem e) => e.question.id)
                    .toList(),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(height: AppSpacing.sm),
          itemBuilder: (BuildContext context, int index) {
            final SavedQuestionItem entry = items[index];
            final StudyQuestionItem q = entry.question;
            return AppCard(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: StatusBadge(
                          label: entry.topicTitle,
                          tone: isWrongTab
                              ? StatusBadgeTone.danger
                              : StatusBadgeTone.warning,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      TextButton.icon(
                        onPressed: () => isWrongTab
                            ? _removeWrongQuestion(q.id)
                            : _unbookmarkQuestion(q.id),
                        icon: const Icon(Icons.close_rounded, size: 16),
                        label: Text(l10n.removeAction),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(q.questionText, style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${l10n.correctFeedbackTitle}: ${q.options[q.correctIndex]}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(q.explanation, style: textTheme.bodySmall),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSignsList(
    BuildContext context, {
    required List<TrafficSignItem> signs,
    required String emptyTitle,
    required String emptySubtitle,
  }) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    if (signs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: EmptyStateView(
          title: emptyTitle,
          subtitle: emptySubtitle,
          icon: Icons.favorite_border_rounded,
          actionLabel: l10n.openSignLibraryAction,
          onAction: () => context.push(AppRoutes.trafficSigns),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: signs.length,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext context, int index) {
        final TrafficSignItem sign = signs[index];
        return AppCard(
          padding: AppSpacing.cardPadding,
          onTap: () => context.push('/learn/signs/${sign.id}'),
          child: Row(
            children: <Widget>[
              IndianTrafficSignWidget(
                signId: sign.id,
                category: sign.category,
                size: 56,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(sign.name, style: textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      sign.meaning,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.removeAction,
                onPressed: () => _unbookmarkSign(sign.id),
                icon: const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
