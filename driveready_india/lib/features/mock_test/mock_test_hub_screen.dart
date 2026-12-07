import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/constants/state_exam_configs.dart';
import '../../core/services/app_providers.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/mock_test_models.dart';
import '../../data/repositories/mock_test_repository.dart';

class MockTestHubScreen extends ConsumerStatefulWidget {
  const MockTestHubScreen({super.key});

  @override
  ConsumerState<MockTestHubScreen> createState() => _MockTestHubScreenState();
}

class _MockTestHubScreenState extends ConsumerState<MockTestHubScreen> {
  String? _initializedForState;
  int _questionCount = 15;
  int _durationMinutes = 10;
  int? _passingPercent = 60;

  static const List<int> _questionOptions = <int>[10, 15, 20, 30];
  static const List<int> _durationOptions = <int>[5, 10, 15, 20];
  static const List<int?> _passingOptions = <int?>[null, 60, 70, 80];

  void _syncDefaultsIfNeeded(StateExamConfig config) {
    if (_initializedForState == config.stateCode) {
      return;
    }
    _initializedForState = config.stateCode;
    _questionCount = config.defaultQuestionCount;
    _durationMinutes = config.defaultDurationMinutes;
    _passingPercent = config.referencePassingPercent;
  }

  void _launchExam(StateExamConfig stateConfig) {
    final MockTestConfig config = MockTestConfig(
      stateCode: stateConfig.stateCode,
      stateName: stateConfig.stateName,
      questionCount: _questionCount,
      durationMinutes: _durationMinutes,
      passingPercent: _passingPercent,
    );
    context.push(AppRoutes.mockTestExam, extra: config);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettingsState settings = ref.watch(appSettingsProvider);
    final AsyncValue<MockTestHubOverview> hubAsync = ref.watch(
      mockTestHubOverviewProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mockTestHubTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.analyticsScreenTitle,
            onPressed: () => context.push(AppRoutes.analytics),
            icon: const Icon(Icons.insights_rounded),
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
          data: (MockTestHubOverview overview) {
            _syncDefaultsIfNeeded(overview.stateConfig);
            final StateExamConfig stateCfg = overview.stateConfig;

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
                      // State Simulation Header Card
                      Container(
                        width: double.infinity,
                        padding: AppSpacing.cardPaddingLarge,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: AppRadii.borderRadiusLg,
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            StatusBadge(
                              label: l10n.customSimulationBadge,
                              tone: StatusBadgeTone.warning,
                              icon: Icons.tune_rounded,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              '${stateCfg.stateName} (${stateCfg.stateCode})',
                              style: textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              stateCfg.localizedNotice(settings.languageCode),
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppButton(
                              label: l10n.startMockTestAction,
                              icon: Icons.play_arrow_rounded,
                              variant: AppButtonVariant.accent,
                              onPressed: () => _launchExam(stateCfg),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Configurable Test Settings Card
                      SectionHeader(title: l10n.examSettingsTitle),
                      const SizedBox(height: AppSpacing.xs),
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.questionCountLabel,
                              style: textTheme.labelMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: _questionOptions.map((int count) {
                                final bool selected = _questionCount == count;
                                return ChoiceChip(
                                  label: Text('$count Qs'),
                                  selected: selected,
                                  onSelected: (_) {
                                    setState(() {
                                      _questionCount = count;
                                    });
                                  },
                                  selectedColor: isDark
                                      ? AppColors.accentDarkSoft
                                      : AppColors.accentSoft,
                                  labelStyle: textTheme.labelMedium?.copyWith(
                                    color: selected ? AppColors.accent : null,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  side: BorderSide(
                                    color: selected
                                        ? AppColors.accent
                                        : (isDark
                                              ? AppColors.darkBorder
                                              : AppColors.lightBorder),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.examDurationLabel,
                              style: textTheme.labelMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: _durationOptions.map((int mins) {
                                final bool selected = _durationMinutes == mins;
                                return ChoiceChip(
                                  label: Text('$mins min'),
                                  selected: selected,
                                  onSelected: (_) {
                                    setState(() {
                                      _durationMinutes = mins;
                                    });
                                  },
                                  selectedColor: isDark
                                      ? AppColors.accentDarkSoft
                                      : AppColors.accentSoft,
                                  labelStyle: textTheme.labelMedium?.copyWith(
                                    color: selected ? AppColors.accent : null,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  side: BorderSide(
                                    color: selected
                                        ? AppColors.accent
                                        : (isDark
                                              ? AppColors.darkBorder
                                              : AppColors.lightBorder),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.passingBenchmarkLabel,
                              style: textTheme.labelMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: _passingOptions.map((int? pct) {
                                final bool selected = _passingPercent == pct;
                                final String label = pct == null
                                    ? l10n.ungradedPracticeLabel
                                    : '$pct%';
                                return ChoiceChip(
                                  label: Text(label),
                                  selected: selected,
                                  onSelected: (_) {
                                    setState(() {
                                      _passingPercent = pct;
                                    });
                                  },
                                  selectedColor: isDark
                                      ? AppColors.accentDarkSoft
                                      : AppColors.accentSoft,
                                  labelStyle: textTheme.labelMedium?.copyWith(
                                    color: selected ? AppColors.accent : null,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  side: BorderSide(
                                    color: selected
                                        ? AppColors.accent
                                        : (isDark
                                              ? AppColors.darkBorder
                                              : AppColors.lightBorder),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Exam Instructions Card
                      SectionHeader(title: l10n.examInstructionsTitle),
                      const SizedBox(height: AppSpacing.xs),
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          children: <String>[
                            l10n.examInstruction1,
                            l10n.examInstruction2,
                            l10n.examInstruction3,
                            l10n.examInstruction4,
                          ].map((String line) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                      line,
                                      style: textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Real Local Mock Attempts History
                      SectionHeader(
                        title:
                            '${l10n.latestTestTitle} (${overview.totalAttempts})',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (overview.recentAttempts.isEmpty)
                        EmptyStateView(
                          title: l10n.noTestsEmptyTitle,
                          subtitle: l10n.noTestsEmptySubtitle,
                          icon: Icons.assignment_outlined,
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: overview.recentAttempts.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(height: AppSpacing.xs),
                          itemBuilder: (BuildContext context, int index) {
                            final MockAttemptHistorySummary item =
                                overview.recentAttempts[index];
                            final int pct = item.scorePercent.round();
                            return AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm + 2,
                              ),
                              onTap: () async {
                                final MockTestAttemptResult? fullResult =
                                    await ref
                                        .read(mockTestRepositoryProvider)
                                        .getAttemptResultById(
                                          attemptId: item.id,
                                          languageCode: settings.languageCode,
                                        );
                                if (fullResult != null && context.mounted) {
                                  context.push(
                                    AppRoutes.mockTestResult,
                                    extra: fullResult,
                                  );
                                }
                              },
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 48,
                                    height: 48,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color:
                                          (item.passed == false
                                                  ? AppColors.danger
                                                  : AppColors.accent)
                                              .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$pct%',
                                      style: AppTypography.tabularMetric(
                                        textTheme.titleSmall!.copyWith(
                                          color: item.passed == false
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
                                          '${item.stateCode} Simulation • ${item.correctCount}/${item.totalQuestions}',
                                          style: textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${l10n.timeTakenLabel}: ${_formatDuration(item.timeTakenSeconds)}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (item.passed != null)
                                    StatusBadge(
                                      label: item.passed! ? 'PASS' : 'RETRY',
                                      tone: item.passed!
                                          ? StatusBadgeTone.success
                                          : StatusBadgeTone.warning,
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        l10n.rtoDisclaimer,
                        textAlign: TextAlign.center,
                        style: textTheme.labelSmall,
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

  String _formatDuration(int totalSeconds) {
    final int mins = totalSeconds ~/ 60;
    final int secs = totalSeconds % 60;
    return '${mins}m ${secs.toString().padLeft(2, '0')}s';
  }
}
