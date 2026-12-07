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
import '../../data/models/mock_test_models.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/repositories/learning_repository.dart';
import '../../data/repositories/mock_test_repository.dart';
import '../../data/repositories/practice_repository.dart';
import '../traffic_signs/widgets/indian_traffic_sign_widget.dart';

class MockExamScreen extends ConsumerStatefulWidget {
  const MockExamScreen({super.key, required this.config});

  final MockTestConfig config;

  @override
  ConsumerState<MockExamScreen> createState() => _MockExamScreenState();
}

class _MockExamScreenState extends ConsumerState<MockExamScreen> {
  List<MockExamQuestion>? _questions;
  int _currentIndex = 0;
  late int _remainingSeconds;
  Timer? _countdownTimer;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.config.totalDurationSeconds;
    _initExam();
  }

  Future<void> _initExam() async {
    final AppSettingsState settings = ref.read(appSettingsProvider);
    final List<MockExamQuestion> generated = await ref
        .read(mockTestRepositoryProvider)
        .generateExamQuestions(
          config: widget.config,
          languageCode: settings.languageCode,
        );
    if (!mounted) {
      return;
    }
    setState(() {
      _questions = generated;
    });
    _startTimer();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted || _isSubmitting) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        setState(() {
          _remainingSeconds = 0;
        });
        timer.cancel();
        _submitExam(autoSubmittedOnTimeout: true);
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _selectOption(int optionIndex) {
    if (_questions == null || _isSubmitting) {
      return;
    }
    final AppSettingsState settings = ref.read(appSettingsProvider);
    if (settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _questions![_currentIndex] = _questions![_currentIndex].copyWith(
        selectedOptionIndex: optionIndex,
        isVisited: true,
      );
    });
  }

  void _clearSelection() {
    if (_questions == null || _isSubmitting) {
      return;
    }
    setState(() {
      _questions![_currentIndex] = _questions![_currentIndex].copyWith(
        clearSelection: true,
      );
    });
  }

  void _toggleMarkForReview() {
    if (_questions == null || _isSubmitting) {
      return;
    }
    final MockExamQuestion current = _questions![_currentIndex];
    setState(() {
      _questions![_currentIndex] = current.copyWith(
        isMarkedForReview: !current.isMarkedForReview,
      );
    });
  }

  void _jumpToQuestion(int targetIndex) {
    if (_questions == null ||
        targetIndex < 0 ||
        targetIndex >= _questions!.length) {
      return;
    }
    setState(() {
      _currentIndex = targetIndex;
      _questions![targetIndex] = _questions![targetIndex].copyWith(
        isVisited: true,
      );
    });
  }

  Future<bool> _confirmExitExam() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.leaveExamTitle),
          content: Text(l10n.leaveExamBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.stayInExamAction),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                l10n.leaveExamAction,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<void> _confirmAndSubmit() async {
    if (_questions == null || _isSubmitting) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int answeredCount = _questions!
        .where((MockExamQuestion q) => q.isAnswered)
        .length;
    final int unansweredCount = _questions!.length - answeredCount;
    final int markedCount = _questions!
        .where((MockExamQuestion q) => q.isMarkedForReview)
        .length;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.submitExamConfirmTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.submitExamConfirmBody),
              const SizedBox(height: AppSpacing.md),
              Text('${l10n.answeredLegend}: $answeredCount'),
              Text('${l10n.unansweredLegend}: $unansweredCount'),
              Text('${l10n.reviewLegend}: $markedCount'),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancelAction),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.confirmSubmitAction),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _submitExam(autoSubmittedOnTimeout: false);
    }
  }

  Future<void> _submitExam({required bool autoSubmittedOnTimeout}) async {
    if (_questions == null || _isSubmitting) {
      return;
    }
    setState(() {
      _isSubmitting = true;
    });
    _countdownTimer?.cancel();

    final AppSettingsState settings = ref.read(appSettingsProvider);
    final int elapsed = (widget.config.totalDurationSeconds - _remainingSeconds)
        .clamp(0, widget.config.totalDurationSeconds);

    final MockTestAttemptResult result = await ref
        .read(mockTestRepositoryProvider)
        .evaluateAndSaveAttempt(
          config: widget.config,
          questions: _questions!,
          timeTakenSeconds: elapsed,
          autoSubmittedOnTimeout: autoSubmittedOnTimeout,
          languageCode: settings.languageCode,
        );

    ref.invalidate(mockTestHubOverviewProvider);
    ref.invalidate(practiceHubOverviewProvider);
    ref.invalidate(dashboardSummaryProvider);

    if (!mounted) {
      return;
    }
    context.pushReplacement(AppRoutes.mockTestResult, extra: result);
  }

  void _openQuestionPalette() {
    if (_questions == null) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final TextTheme textTheme = Theme.of(context).textTheme;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (BuildContext sheetContext) {
        final int answeredCount = _questions!
            .where((MockExamQuestion q) => q.isAnswered)
            .length;
        final int reviewCount = _questions!
            .where((MockExamQuestion q) => q.isMarkedForReview)
            .length;
        final int unansweredCount = _questions!.length - answeredCount;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      l10n.questionPaletteTitle,
                      style: textTheme.titleLarge,
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    _LegendItem(
                      color: AppColors.accent,
                      label: '${l10n.answeredLegend} ($answeredCount)',
                    ),
                    _LegendItem(
                      color: AppColors.warning,
                      label: '${l10n.reviewLegend} ($reviewCount)',
                    ),
                    _LegendItem(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                      label: '${l10n.unansweredLegend} ($unansweredCount)',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: GridView.builder(
                    shrinkWrap: true,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          mainAxisSpacing: AppSpacing.xs,
                          crossAxisSpacing: AppSpacing.xs,
                          childAspectRatio: 1.25,
                        ),
                    itemCount: _questions!.length,
                    itemBuilder: (BuildContext context, int idx) {
                      final MockExamQuestion item = _questions![idx];
                      final bool isCurrent = idx == _currentIndex;

                      Color tileBg;
                      Color textColor;
                      if (item.isMarkedForReview) {
                        tileBg = AppColors.warning;
                        textColor = Colors.white;
                      } else if (item.isAnswered) {
                        tileBg = AppColors.accent;
                        textColor = Colors.white;
                      } else {
                        tileBg = isDark
                            ? AppColors.darkSurfaceElevated
                            : AppColors.lightSurfaceElevated;
                        textColor = isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary;
                      }

                      return InkWell(
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _jumpToQuestion(idx);
                        },
                        borderRadius: AppRadii.borderRadiusSm,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tileBg,
                            borderRadius: AppRadii.borderRadiusSm,
                            border: Border.all(
                              color: isCurrent
                                  ? (isDark ? Colors.white : AppColors.primary)
                                  : Colors.transparent,
                              width: isCurrent ? 2.5 : 1,
                            ),
                          ),
                          child: Text(
                            '${idx + 1}',
                            style: AppTypography.tabularMetric(
                              textTheme.labelLarge!.copyWith(
                                color: textColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.submitExamAction,
                  icon: Icons.check_circle_outline_rounded,
                  variant: AppButtonVariant.primary,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _confirmAndSubmit();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<TrafficSignItem> allSigns =
        ref.watch(trafficSignsProvider).value ?? <TrafficSignItem>[];

    if (_questions == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.mockTestHubTitle)),
        body: LoadingStateView(message: l10n.loadingMessage),
      );
    }

    if (_questions!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.mockTestHubTitle)),
        body: Center(
          child: EmptyStateView(
            title: l10n.emptyStateDefaultTitle,
            subtitle: l10n.emptyStateDefaultSubtitle,
          ),
        ),
      );
    }

    final MockExamQuestion current = _questions![_currentIndex];
    final int answeredCount = _questions!
        .where((MockExamQuestion q) => q.isAnswered)
        .length;

    final StatusBadgeTone timerTone = _remainingSeconds <= 20
        ? StatusBadgeTone.danger
        : (_remainingSeconds <= 60
              ? StatusBadgeTone.warning
              : StatusBadgeTone.info);

    TrafficSignItem? linkedSign;
    if (current.question.signId != null) {
      linkedSign = allSigns.cast<TrafficSignItem?>().firstWhere(
        (TrafficSignItem? s) => s?.id == current.question.signId,
        orElse: () => null,
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) {
          return;
        }
        final bool shouldLeave = await _confirmExitExam();
        if (shouldLeave && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.leaveExamAction,
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              final bool shouldLeave = await _confirmExitExam();
              if (shouldLeave && context.mounted) {
                context.pop();
              }
            },
          ),
          title: Text('${widget.config.stateCode} Mock Exam'),
          actions: <Widget>[
            SpeakTextButton(
              textToRead:
                  '${current.question.questionText}. ${current.displayOptions.join(". ")}',
              compact: true,
            ),
            Center(
              child: StatusBadge(
                label: _formatTimer(_remainingSeconds),
                tone: timerTone,
                icon: Icons.timer_outlined,
              ),
            ),
            IconButton(
              tooltip: l10n.questionPaletteTitle,
              onPressed: _openQuestionPalette,
              icon: Badge(
                label: Text('$answeredCount/${_questions!.length}'),
                backgroundColor: AppColors.accent,
                child: const Icon(Icons.grid_view_rounded),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: <Widget>[
              // Question Header & Review/Clear Controls
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Row(
                    children: <Widget>[
                      Text(
                        l10n.questionProgressLabel(
                          _currentIndex + 1,
                          _questions!.length,
                        ),
                        style: textTheme.labelLarge,
                      ),
                      const Spacer(),
                      if (current.isMarkedForReview)
                        StatusBadge(
                          label: l10n.markedForReviewLabel,
                          tone: StatusBadgeTone.warning,
                          icon: Icons.flag_rounded,
                        ),
                    ],
                  ),
                ),
              ),

              // Question & Options Body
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
                                  current.question.questionText,
                                  style: textTheme.titleLarge,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Options List
                          ...List<Widget>.generate(
                            current.displayOptions.length,
                            (int idx) {
                              final bool isSelected =
                                  current.selectedOptionIndex == idx;
                              final String optionBadge = String.fromCharCode(
                                65 + idx,
                              );

                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: AppCard(
                                  padding: AppSpacing.cardPadding,
                                  borderColor: isSelected
                                      ? AppColors.accent
                                      : null,
                                  backgroundColor: isSelected
                                      ? (isDark
                                            ? AppColors.accentDarkSoft
                                            : AppColors.accentSoft)
                                      : null,
                                  onTap: () => _selectOption(idx),
                                  child: Row(
                                    children: <Widget>[
                                      Container(
                                        width: 32,
                                        height: 32,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.accent
                                              : (isDark
                                                    ? AppColors
                                                          .darkSurfaceElevated
                                                    : AppColors
                                                          .lightSurfaceElevated),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          optionBadge,
                                          style: AppTypography.tabularMetric(
                                            textTheme.labelLarge!.copyWith(
                                              color: isSelected
                                                  ? Colors.white
                                                  : null,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          current.displayOptions[idx],
                                          style: textTheme.bodyLarge,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Icon(
                                        isSelected
                                            ? Icons.radio_button_checked_rounded
                                            : Icons
                                                  .radio_button_unchecked_rounded,
                                        color: isSelected
                                            ? AppColors.accent
                                            : (isDark
                                                  ? AppColors.darkTextSecondary
                                                  : AppColors
                                                        .lightTextSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: AppSpacing.xs),

                          // Mark for Review & Clear Answer Secondary Actions
                          Row(
                            children: <Widget>[
                              OutlinedButton.icon(
                                onPressed: _toggleMarkForReview,
                                icon: Icon(
                                  current.isMarkedForReview
                                      ? Icons.flag_rounded
                                      : Icons.outlined_flag_rounded,
                                  size: 18,
                                  color: AppColors.warning,
                                ),
                                label: Text(l10n.markForReviewAction),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(
                                    AppAccessibility.minTapTarget,
                                    AppAccessibility.minTapTarget,
                                  ),
                                  side: BorderSide(
                                    color: current.isMarkedForReview
                                        ? AppColors.warning
                                        : (isDark
                                              ? AppColors.darkBorder
                                              : AppColors.lightBorder),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              if (current.isAnswered)
                                TextButton.icon(
                                  onPressed: _clearSelection,
                                  icon: const Icon(
                                    Icons.backspace_outlined,
                                    size: 18,
                                  ),
                                  label: Text(l10n.clearAnswerAction),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(
                                      AppAccessibility.minTapTarget,
                                      AppAccessibility.minTapTarget,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom Exam Navigation Bar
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
                              ? () => _jumpToQuestion(_currentIndex - 1)
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _currentIndex < _questions!.length - 1
                            ? AppButton(
                                label: l10n.nextAction,
                                icon: Icons.arrow_forward_rounded,
                                variant: AppButtonVariant.primary,
                                onPressed: () =>
                                    _jumpToQuestion(_currentIndex + 1),
                              )
                            : AppButton(
                                label: l10n.submitExamAction,
                                icon: Icons.check_circle_outline_rounded,
                                variant: AppButtonVariant.accent,
                                isLoading: _isSubmitting,
                                onPressed: _confirmAndSubmit,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimer(int totalSeconds) {
    final int mins = totalSeconds ~/ 60;
    final int secs = totalSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
