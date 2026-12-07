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

class TabOverviewScreen extends ConsumerWidget {
  const TabOverviewScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.icon,
    this.showQuickPreferences = false,
  });

  final String title;
  final String subtitle;
  final String badgeLabel;
  final IconData icon;
  final bool showQuickPreferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettingsState settings = ref.watch(appSettingsProvider);
    final IndianStateInfo stateInfo = IndianRegions.findByCode(
      settings.stateCode,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppCard(
                    padding: AppSpacing.cardPaddingLarge,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.14),
                                borderRadius: AppRadii.borderRadiusSm,
                              ),
                              child: Icon(
                                icon,
                                color: AppColors.accent,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            StatusBadge(
                              label: badgeLabel,
                              tone: StatusBadgeTone.info,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(title, style: textTheme.headlineSmall),
                        const SizedBox(height: AppSpacing.xs),
                        Text(subtitle, style: textTheme.bodyMedium),
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          label: l10n.navHome,
                          icon: Icons.home_rounded,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => context.go(AppRoutes.home),
                        ),
                      ],
                    ),
                  ),
                  if (showQuickPreferences) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Active Study Configuration',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.location_on_outlined),
                            title: Text('${stateInfo.name} (${stateInfo.code})'),
                            subtitle: Text(stateInfo.transportAuthority),
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.language_rounded),
                            title: Text(
                              'Language: ${settings.languageCode.toUpperCase()}',
                            ),
                            subtitle: const Text('Offline ARB + Local Content'),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            secondary: const Icon(Icons.dark_mode_outlined),
                            title: const Text('Dark Appearance'),
                            value: settings.themeMode == ThemeMode.dark,
                            onChanged: (bool isDark) {
                              ref
                                  .read(appSettingsProvider.notifier)
                                  .setThemeMode(
                                    isDark ? ThemeMode.dark : ThemeMode.light,
                                  );
                            },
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
    );
  }
}
