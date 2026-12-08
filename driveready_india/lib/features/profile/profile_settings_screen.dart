import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/indian_states.dart';
import '../../core/services/app_providers.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/local/offline_data_validator.dart';
import '../../data/repositories/analytics_repository.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/repositories/learning_repository.dart';
import '../../data/repositories/mock_test_repository.dart';
import '../../data/repositories/practice_repository.dart';
import '../../data/repositories/revision_repository.dart';

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProfileSettingsScreen> createState() =>
      _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends ConsumerState<ProfileSettingsScreen> {
  bool _isResetting = false;

  static const List<int> _goalOptions = <int>[5, 10, 15, 20, 30];

  Future<void> _showStatePicker(
    BuildContext context,
    String currentStateCode,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    String searchQuery = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setModalState) {
            final String q = searchQuery.trim().toLowerCase();
            final List<IndianStateInfo> filtered = IndianRegions.statesAndUTs
                .where((IndianStateInfo s) {
                  if (q.isEmpty) {
                    return true;
                  }
                  return s.name.toLowerCase().contains(q) ||
                      s.code.toLowerCase().contains(q);
                })
                .toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.selectStateTitle,
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      decoration: InputDecoration(
                        hintText: l10n.searchStateHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                      ),
                      onChanged: (String val) {
                        setModalState(() {
                          searchQuery = val;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 360),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        itemBuilder: (BuildContext listCtx, int index) {
                          final IndianStateInfo item = filtered[index];
                          final bool isSelected = item.code == currentStateCode;
                          return ListTile(
                            title: Text('${item.name} (${item.code})'),
                            subtitle: Text(
                              item.transportAuthority,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: isSelected
                                ? const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.accent,
                                  )
                                : null,
                            onTap: () async {
                              await ref
                                  .read(appSettingsProvider.notifier)
                                  .setIndianState(item.code);
                              if (sheetContext.mounted) {
                                Navigator.of(sheetContext).pop();
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmAndResetProgress(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.resetProgressConfirmTitle),
          content: Text(l10n.resetProgressConfirmBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancelAction),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.resetProgressAction),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _isResetting = true;
    });

    await ref.read(appDatabaseProvider).resetLocalProgress();
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(learningTopicsProvider);
    ref.invalidate(trafficSignsProvider);
    ref.invalidate(practiceHubOverviewProvider);
    ref.invalidate(mockTestHubOverviewProvider);
    ref.invalidate(analyticsOverviewProvider);
    ref.invalidate(savedNotebookProvider);
    ref.invalidate(dailyChallengeOverviewProvider);
    ref.invalidate(quickRevisionBundleProvider);
    ref.invalidate(offlineValidationReportProvider);

    if (!mounted) {
      return;
    }
    setState(() {
      _isResetting = false;
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.resetProgressSuccessNotice),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettingsState settings = ref.watch(appSettingsProvider);
    final AppSettingsNotifier notifier = ref.read(appSettingsProvider.notifier);
    final IndianStateInfo stateInfo = IndianRegions.findByCode(
      settings.stateCode,
    );
    final AsyncValue<OfflineValidationReport> validationAsync = ref.watch(
      offlineValidationReportProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    const List<({String code, String nativeName, String englishName})>
    languages = <({String code, String nativeName, String englishName})>[
      (code: 'en', nativeName: 'English', englishName: 'English'),
      (code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
      (code: 'gu', nativeName: 'ગુજરાતી', englishName: 'Gujarati'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileScreenTitle),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.cardPaddingLarge,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: AppRadii.borderRadiusLg,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 54,
                          height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            stateInfo.code,
                            style: AppTypography.tabularMetric(
                              textTheme.titleLarge!.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.appName,
                                style: textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${stateInfo.name} (${stateInfo.code}) • ${settings.languageCode.toUpperCase()}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  SectionHeader(title: l10n.studyPreferencesSectionTitle),
                  const SizedBox(height: AppSpacing.xs),
                  AppCard(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.selectLanguageTitle,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: languages.map((
                            ({
                              String code,
                              String nativeName,
                              String englishName,
                            })
                            lang,
                          ) {
                            final bool selected =
                                settings.languageCode == lang.code;
                            return ChoiceChip(
                              label: Text(
                                '${lang.nativeName} (${lang.englishName})',
                              ),
                              selected: selected,
                              onSelected: (_) => notifier.setLanguage(lang.code),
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
                          }).toList(),
                        ),
                        const Divider(height: AppSpacing.lg),

                        InkWell(
                          onTap: () =>
                              _showStatePicker(context, settings.stateCode),
                          borderRadius: AppRadii.borderRadiusSm,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        l10n.selectStateTitle,
                                        style: textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${stateInfo.name} (${stateInfo.code})',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: AppSpacing.lg),

                        Text(
                          l10n.dailyGoalTitle,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: _goalOptions.map((int goal) {
                            final bool selected = settings.dailyGoal == goal;
                            return ChoiceChip(
                              label: Text('$goal Qs'),
                              selected: selected,
                              onSelected: (_) => notifier.setDailyGoal(goal),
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
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  SectionHeader(title: l10n.appearanceSectionTitle),
                  const SizedBox(height: AppSpacing.xs),
                  AppCard(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(l10n.themeModeLabel, style: textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: <Widget>[
                            _buildThemeChip(
                              context,
                              label: l10n.themeSystemLabel,
                              mode: ThemeMode.system,
                              current: settings.themeMode,
                              onSelect: notifier.setThemeMode,
                            ),
                            _buildThemeChip(
                              context,
                              label: l10n.themeLightLabel,
                              mode: ThemeMode.light,
                              current: settings.themeMode,
                              onSelect: notifier.setThemeMode,
                            ),
                            _buildThemeChip(
                              context,
                              label: l10n.themeDarkLabel,
                              mode: ThemeMode.dark,
                              current: settings.themeMode,
                              onSelect: notifier.setThemeMode,
                            ),
                          ],
                        ),
                        const Divider(height: AppSpacing.lg),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          activeTrackColor: AppColors.accent,
                          title: Text(
                            l10n.hapticsFeedbackLabel,
                            style: textTheme.titleSmall,
                          ),
                          subtitle: Text(
                            l10n.hapticsFeedbackSubtitle,
                            style: textTheme.bodySmall,
                          ),
                          value: settings.hapticsEnabled,
                          onChanged: notifier.setHapticsEnabled,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  SectionHeader(title: l10n.dataPrivacySectionTitle),
                  const SizedBox(height: AppSpacing.xs),
                  AppCard(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              l10n.offlineStorageStatusTitle,
                              style: textTheme.titleSmall,
                            ),
                            validationAsync.when(
                              data: (OfflineValidationReport rep) => StatusBadge(
                                label: rep.isValid ? 'VERIFIED' : 'CHECK',
                                tone: rep.isValid
                                    ? StatusBadgeTone.success
                                    : StatusBadgeTone.warning,
                              ),
                              loading: () => const StatusBadge(
                                label: '...',
                                tone: StatusBadgeTone.neutral,
                              ),
                              error: (Object err, StackTrace st) =>
                                  const StatusBadge(
                                    label: 'OFFLINE',
                                    tone: StatusBadgeTone.info,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        validationAsync.when(
                          data: (OfflineValidationReport rep) => Text(
                            '${rep.topicsCount} Topics • ${rep.signsCount} Signs • ${rep.questionsCount} MCQs • SQLite v${rep.databaseVersion}',
                            style: textTheme.bodySmall,
                          ),
                          loading: () => Text(
                            l10n.loadingMessage,
                            style: textTheme.bodySmall,
                          ),
                          error: (Object e, StackTrace s) => Text(
                            l10n.offlineReadyBadge,
                            style: textTheme.bodySmall,
                          ),
                        ),
                        const Divider(height: AppSpacing.lg),
                        AppButton(
                          label: l10n.resetProgressAction,
                          icon: Icons.restart_alt_rounded,
                          variant: AppButtonVariant.primary,
                          isLoading: _isResetting,
                          onPressed: () => _confirmAndResetProgress(context),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.resetProgressSubtitle,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  SectionHeader(title: l10n.aboutAppSectionTitle),
                  const SizedBox(height: AppSpacing.xs),
                  AppCard(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${l10n.appName} (${AppConstants.packageId})',
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.rtoDisclaimer, style: textTheme.bodySmall),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          label: l10n.rtoGuideTitle,
                          icon: Icons.account_balance_rounded,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => context.push(AppRoutes.rtoGuide),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThemeChip(
    BuildContext context, {
    required String label,
    required ThemeMode mode,
    required ThemeMode current,
    required Future<void> Function(ThemeMode) onSelect,
  }) {
    final bool selected = current == mode;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelect(mode),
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
}
