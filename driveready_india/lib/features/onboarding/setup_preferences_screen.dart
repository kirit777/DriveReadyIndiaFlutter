import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/constants/indian_states.dart';
import '../../core/services/app_providers.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_badge.dart';

class SetupPreferencesScreen extends ConsumerStatefulWidget {
  const SetupPreferencesScreen({super.key});

  @override
  ConsumerState<SetupPreferencesScreen> createState() =>
      _SetupPreferencesScreenState();
}

class _SetupPreferencesScreenState
    extends ConsumerState<SetupPreferencesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSaving = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _finishSetup() async {
    if (_isSaving) {
      return;
    }
    setState(() {
      _isSaving = true;
    });
    await ref.read(appSettingsProvider.notifier).completeOnboarding();
    if (!mounted) {
      return;
    }
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettingsState settings = ref.watch(appSettingsProvider);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final String normalizedQuery = _searchQuery.trim().toLowerCase();
    final List<IndianStateInfo> filteredStates = IndianRegions.statesAndUTs
        .where((IndianStateInfo item) {
          if (normalizedQuery.isEmpty) {
            return true;
          }
          return item.name.toLowerCase().contains(normalizedQuery) ||
              item.code.toLowerCase().contains(normalizedQuery);
        })
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.screenPadding,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        StatusBadge(
                          label: l10n.setupStepBadge,
                          tone: StatusBadgeTone.info,
                          icon: Icons.tune_rounded,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.selectLanguageTitle,
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.selectLanguageSubtitle,
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: IndianRegions.supportedLanguages.map((
                            SupportedLanguageOption lang,
                          ) {
                            final bool isSelected =
                                settings.languageCode == lang.code;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: lang ==
                                          IndianRegions
                                              .supportedLanguages
                                              .last
                                      ? 0
                                      : AppSpacing.xs,
                                ),
                                child: AppCard(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.md,
                                  ),
                                  borderColor: isSelected
                                      ? AppColors.accent
                                      : null,
                                  backgroundColor: isSelected
                                      ? (isDark
                                            ? AppColors.accentDarkSoft
                                            : AppColors.accentSoft)
                                      : null,
                                  onTap: () {
                                    ref
                                        .read(appSettingsProvider.notifier)
                                        .setLanguage(lang.code);
                                  },
                                  child: Column(
                                    children: <Widget>[
                                      Text(
                                        lang.scriptBadge,
                                        style: textTheme.titleMedium?.copyWith(
                                          color: isSelected
                                              ? AppColors.accent
                                              : null,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        lang.nativeName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        lang.englishName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          l10n.selectStateTitle,
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.selectStateSubtitle,
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _searchController,
                          onChanged: (String value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: l10n.searchStateHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _searchQuery = '';
                                      });
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredStates.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(height: AppSpacing.xs),
                          itemBuilder: (BuildContext context, int index) {
                            final IndianStateInfo stateInfo =
                                filteredStates[index];
                            final bool isSelected =
                                settings.stateCode == stateInfo.code;
                            return AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm + 2,
                              ),
                              borderColor: isSelected ? AppColors.accent : null,
                              backgroundColor: isSelected
                                  ? (isDark
                                        ? AppColors.accentDarkSoft
                                        : AppColors.accentSoft)
                                  : null,
                              onTap: () {
                                ref
                                    .read(appSettingsProvider.notifier)
                                    .setIndianState(stateInfo.code);
                              },
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 40,
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.accent
                                          : (isDark
                                                ? AppColors.darkSurfaceElevated
                                                : AppColors
                                                      .lightSurfaceElevated),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      stateInfo.code,
                                      style: textTheme.labelLarge?.copyWith(
                                        color: isSelected ? Colors.white : null,
                                        fontWeight: FontWeight.w800,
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
                                          stateInfo.name,
                                          style: textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          stateInfo.transportAuthority,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    color: isSelected
                                        ? AppColors.accent
                                        : (isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.lightTextSecondary),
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
                constraints: const BoxConstraints(maxWidth: 520),
                child: AppButton(
                  label: l10n.completeSetupAction,
                  icon: Icons.arrow_forward_rounded,
                  variant: AppButtonVariant.accent,
                  isLoading: _isSaving,
                  onPressed: _finishSetup,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
