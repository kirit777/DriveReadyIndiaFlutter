import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/services/app_providers.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/speak_text_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/learning_models.dart';
import '../../data/models/practice_models.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/repositories/learning_repository.dart';
import '../../data/repositories/practice_repository.dart';
import '../../data/repositories/revision_repository.dart';
import '../traffic_signs/widgets/indian_traffic_sign_widget.dart';

class PracticeSessionScreen extends ConsumerStatefulWidget {
  const PracticeSessionScreen({super.key, required this.config});

  final PracticeSessionConfig config;

  @override
  ConsumerState<PracticeSessionScreen> createState() =>
      _PracticeSessionScreenState();
}

class _PracticeSessionScreenState extends ConsumerState<PracticeSessionScreen> {
  List<PracticeQuestionCardData>? _cards;
  final Map<int, int> _selectedOptions = <int, int>{};
  int _currentIndex = 0;
  int _elapsedSeconds = 0;
  Timer? _timer;
  bool _isFinishing = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _elapsedSeconds++;
        });
      }
    });
  }

  Future<void> _loadQuestions() async {
    final AppSettingsState settings = ref.read(appSettingsProvider);
    final List<PracticeQuestionCardData> items = await ref
        .read(practiceRepositoryProvider)
        .buildSessionQuestions(
          config: widget.config,
          languageCode: settings.languageCode,
        );
    if (mounted) {
      setState(() {
        _cards = items;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _selectOption(int optionIndex) async {
    if (_cards == null || _selectedOptions.containsKey(_currentIndex)) {
      return;
    }
    final PracticeQuestionCardData card = _cards![_currentIndex];
    final bool isCorrect = optionIndex == card.displayCorrectIndex;
    final AppSettingsState settings = ref.read(appSettingsProvider);

    if (settings.hapticsEnabled) {
      if (isCorrect) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    }

    setState(() {
      _selectedOptions[_currentIndex] = optionIndex;
      _cards![_currentIndex] = card.copyWith(
        inWrongNotebook: !isCorrect,
      );
    });

    await ref
        .read(practiceRepositoryProvider)
        .recordQuestionAnswer(
          questionId: card.question.id,
          isCorrect: isCorrect,
        );
  }

  Future<void> _toggleBookmark() async {
    if (_cards == null) {
      return;
    }
    final PracticeQuestionCardData card = _cards![_currentIndex];
    final bool nextValue = !card.isBookmarked;
    setState(() {
      _cards![_currentIndex] = card.copyWith(isBookmarked: nextValue);
    });
    await ref
        .read(practiceRepositoryProvider)
        .toggleQuestionBookmark(
          questionId: card.question.id,
          isBookmarked: nextValue,
        );
  }

  Future<void> _finishSession() async {
    if (_cards == null || _isFinishing) {
      return;
    }
    setState(() {
      _isFinishing = true;
    });
    _timer?.cancel();

    int correct = 0;
    int incorrect = 0;
    int skipped = 0;
    final List<PracticeAnswerOutcome> outcomes = <PracticeAnswerOutcome>[];

    for (int i = 0; i < _cards!.length; i++) {
      final PracticeQuestionCardData card = _cards![i];
      final int? selected = _selectedOptions[i];
      if (selected == null) {
        skipped++;
      } else if (selected == card.displayCorrectIndex) {
        correct++;
      } else {
        incorrect++;
      }

      outcomes.add(
        PracticeAnswerOutcome(
          questionId: card.question.id,
          questionText: card.question.questionText,
          options: card.displayOptions,
          correctIndex: card.displayCorrectIndex,
          selectedIndex: selected,
          explanation: card.question.explanation,
          signId: card.question.signId,
        ),
      );
    }

    final PracticeSessionResult result = PracticeSessionResult(
      config: widget.config,
      totalQuestions: _cards!.length,
      correctCount: correct,
      incorrectCount: incorrect,
      skippedCount: skipped,
      timeTakenSeconds: _elapsedSeconds,
      outcomes: outcomes,
    );

    await ref
        .read(practiceRepositoryProvider)
        .savePracticeSessionResult(result);
    if (widget.config.isDailyChallenge) {
      await ref.read(revisionRepositoryProvider).markDailyChallengeCompleted();
      ref.invalidate(dailyChallengeOverviewProvider);
    }
    ref.invalidate(savedNotebookProvider);
    ref.invalidate(practiceHubOverviewProvider);
    ref.invalidate(dashboardSummaryProvider);

    if (!mounted) {
      return;
    }
    context.pushReplacement(AppRoutes.practiceSummary, extra: result);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<TrafficSignItem> allSigns =
        ref.watch(trafficSignsProvider).value ?? <TrafficSignItem>[];

    if (_cards == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.config.title)),
        body: LoadingStateView(message: l10n.loadingMessage),
      );
    }

    if (_cards!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.config.title)),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: EmptyStateView(
              title: l10n.emptyStateDefaultTitle,
              subtitle: l10n.emptyStateDefaultSubtitle,
              actionLabel: l10n.backToPracticeAction,
              onAction: () => context.pop(),
            ),
          ),
        ),
      );
    }

    final PracticeQuestionCardData card = _cards![_currentIndex];
    final int? selectedOption = _selectedOptions[_currentIndex];
    final bool isAnswered = selectedOption != null;
    final bool isCorrect =
        isAnswered && selectedOption == card.displayCorrectIndex;
    final double progressRatio = (_currentIndex + 1) / _cards!.length;

    TrafficSignItem? linkedSign;
    if (card.question.signId != null) {
      linkedSign = allSigns.cast<TrafficSignItem?>().firstWhere(
        (TrafficSignItem? s) => s?.id == card.question.signId,
        orElse: () => null,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.config.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          SpeakTextButton(
            textToRead:
                '${card.question.questionText}. ${card.displayOptions.join(". ")}',
            compact: true,
          ),
          IconButton(
            tooltip: 'Bookmark Question',
            onPressed: _toggleBookmark,
            icon: Icon(
              card.isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: card.isBookmarked ? AppColors.warning : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Top Progress & Timer Strip
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          l10n.questionProgressLabel(
                            _currentIndex + 1,
                            _cards!.length,
                          ),
                          style: textTheme.labelLarge,
                        ),
                        StatusBadge(
                          label: _formatClock(_elapsedSeconds),
                          tone: StatusBadgeTone.neutral,
                          icon: Icons.timer_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: LinearProgressIndicator(
                        value: progressRatio,
                        minHeight: 6,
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
            ),

            // Question & Options Scroll Area
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.screenPadding,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        AppCard(
                          padding: AppSpacing.cardPaddingLarge,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              if (linkedSign != null) ...<Widget>[
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.md,
                                    ),
                                    child: IndianTrafficSignWidget(
                                      signId: linkedSign.id,
                                      category: linkedSign.category,
                                      size: 96,
                                    ),
                                  ),
                                ),
                              ],
                              Text(
                                card.question.questionText,
                                style: textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Answer Options
                        ...List<Widget>.generate(card.displayOptions.length, (
                          int idx,
                        ) {
                          final bool isThisSelected = selectedOption == idx;
                          final bool isThisCorrect =
                              idx == card.displayCorrectIndex;

                          Color? borderColor;
                          Color? bgColor;
                          IconData trailingIcon =
                              Icons.radio_button_unchecked_rounded;
                          Color iconColor = isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary;

                          if (isAnswered) {
                            if (isThisCorrect) {
                              borderColor = AppColors.success;
                              bgColor = isDark
                                  ? AppColors.successBackgroundDark
                                  : AppColors.successBackgroundLight;
                              trailingIcon = Icons.check_circle_rounded;
                              iconColor = AppColors.success;
                            } else if (isThisSelected) {
                              borderColor = AppColors.danger;
                              bgColor = isDark
                                  ? AppColors.dangerBackgroundDark
                                  : AppColors.dangerBackgroundLight;
                              trailingIcon = Icons.cancel_rounded;
                              iconColor = AppColors.danger;
                            }
                          }

                          final String optionBadge = String.fromCharCode(
                            65 + idx,
                          );

                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: AppCard(
                              padding: AppSpacing.cardPadding,
                              borderColor: borderColor,
                              backgroundColor: bgColor,
                              onTap: isAnswered
                                  ? null
                                  : () => _selectOption(idx),
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 32,
                                    height: 32,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.darkSurfaceElevated
                                          : AppColors.lightSurfaceElevated,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      optionBadge,
                                      style: AppTypography.tabularMetric(
                                        textTheme.labelLarge!,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      card.displayOptions[idx],
                                      style: textTheme.bodyLarge,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Icon(trailingIcon, color: iconColor),
                                ],
                              ),
                            ),
                          );
                        }),

                        // Instant Explanation Card
                        if (isAnswered) ...<Widget>[
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            width: double.infinity,
                            padding: AppSpacing.cardPadding,
                            decoration: BoxDecoration(
                              color: isCorrect
                                  ? (isDark
                                        ? AppColors.successBackgroundDark
                                        : AppColors.successBackgroundLight)
                                  : (isDark
                                        ? AppColors.dangerBackgroundDark
                                        : AppColors.dangerBackgroundLight),
                              borderRadius: AppRadii.borderRadiusMd,
                              border: Border.all(
                                color:
                                    (isCorrect
                                            ? AppColors.success
                                            : AppColors.danger)
                                        .withValues(alpha: 0.4),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Icon(
                                      isCorrect
                                          ? Icons.check_circle_rounded
                                          : Icons.info_rounded,
                                      color: isCorrect
                                          ? AppColors.success
                                          : AppColors.danger,
                                      size: 20,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      isCorrect
                                          ? l10n.correctFeedbackTitle
                                          : l10n.incorrectFeedbackTitle,
                                      style: textTheme.titleSmall?.copyWith(
                                        color: isCorrect
                                            ? AppColors.success
                                            : AppColors.danger,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${l10n.explanationHeading}: ${card.question.explanation}',
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Navigation Bar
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
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: AppButton(
                        label: l10n.previousAction,
                        icon: Icons.arrow_back_rounded,
                        variant: AppButtonVariant.secondary,
                        onPressed: _currentIndex > 0
                            ? () {
                                setState(() {
                                  _currentIndex--;
                                });
                              }
                            : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _currentIndex < _cards!.length - 1
                          ? AppButton(
                              label: l10n.nextAction,
                              icon: Icons.arrow_forward_rounded,
                              variant: AppButtonVariant.primary,
                              onPressed: () {
                                setState(() {
                                  _currentIndex++;
                                });
                              },
                            )
                          : AppButton(
                              label: l10n.finishSessionAction,
                              icon: Icons.check_circle_outline_rounded,
                              variant: AppButtonVariant.accent,
                              isLoading: _isFinishing,
                              onPressed: _finishSession,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatClock(int seconds) {
    final int m = seconds ~/ 60;
    final int s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
