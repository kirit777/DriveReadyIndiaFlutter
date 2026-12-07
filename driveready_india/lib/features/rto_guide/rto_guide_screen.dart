import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/constants/indian_states.dart';
import '../../core/services/app_providers.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/local/rto_guidance_data.dart';

class RtoGuideScreen extends ConsumerStatefulWidget {
  const RtoGuideScreen({super.key});

  @override
  ConsumerState<RtoGuideScreen> createState() => _RtoGuideScreenState();
}

class _RtoGuideScreenState extends ConsumerState<RtoGuideScreen> {
  static const String _prefsChecklistKey = 'rto_guide_checked_ids';
  Set<String> _checkedIds = <String>{};

  @override
  void initState() {
    super.initState();
    _loadChecklistState();
  }

  Future<void> _loadChecklistState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> saved =
        prefs.getStringList(_prefsChecklistKey) ?? <String>[];
    if (mounted) {
      setState(() {
        _checkedIds = saved.toSet();
      });
    }
  }

  Future<void> _toggleChecklistItem(String id) async {
    final Set<String> updated = Set<String>.of(_checkedIds);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }
    setState(() {
      _checkedIds = updated;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsChecklistKey, updated.toList());
  }

  Future<void> _openOfficialPortal(
    BuildContext context,
    RtoOfficialPortalLink portal,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Uri uri = Uri.parse(portal.url);
    bool launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }

    if (!launched) {
      await Clipboard.setData(ClipboardData(text: portal.url));
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${l10n.linkCopiedOfflineNotice}\n${portal.url}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettingsState settings = ref.watch(appSettingsProvider);
    final IndianStateInfo stateInfo = IndianRegions.findByCode(
      settings.stateCode,
    );
    final RtoGuidanceContent content = RtoGuidanceData.forLocaleAndState(
      languageCode: settings.languageCode,
      stateCode: settings.stateCode,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.rtoGuideTitle)),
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
                  // Header Banner with Last Verified Badge
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.cardPaddingLarge,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: AppRadii.borderRadiusLg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: <Widget>[
                            StatusBadge(
                              label: '${stateInfo.name} (${stateInfo.code})',
                              tone: StatusBadgeTone.info,
                              icon: Icons.location_on_outlined,
                            ),
                            StatusBadge(
                              label: l10n.lastVerifiedLabel,
                              tone: StatusBadgeTone.success,
                              icon: Icons.verified_outlined,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.rtoGuideTitle,
                          style: textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.rtoGuideSubtitle,
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Notice that info may change & app does not submit applications
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.cardPadding,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.warningBackgroundDark
                          : AppColors.warningBackgroundLight,
                      borderRadius: AppRadii.borderRadiusMd,
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.warning,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            l10n.rtoInfoChangeNotice,
                            style: textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Interactive Exam Preparation Checklist
                  SectionHeader(
                    title:
                        '${l10n.examChecklistTitle} (${_checkedIds.length}/${content.checklist.length})',
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xxs,
                    ),
                    child: Column(
                      children: content.checklist.map((RtoChecklistItem item) {
                        final bool checked = _checkedIds.contains(item.id);
                        return CheckboxListTile(
                          value: checked,
                          activeColor: AppColors.accent,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            item.label,
                            style: textTheme.bodyMedium?.copyWith(
                              decoration: checked
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          onChanged: (_) => _toggleChecklistItem(item.id),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Required Documents
                  SectionHeader(title: l10n.requiredDocumentsTitle),
                  const SizedBox(height: AppSpacing.xs),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: content.documents.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: AppSpacing.xs),
                    itemBuilder: (BuildContext context, int index) {
                      final RtoGuideSectionItem doc = content.documents[index];
                      return AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(doc.title, style: textTheme.titleSmall),
                            const SizedBox(height: 4),
                            Text(doc.detail, style: textTheme.bodySmall),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Application Steps
                  SectionHeader(title: l10n.applicationStepsTitle),
                  const SizedBox(height: AppSpacing.xs),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: content.steps.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: AppSpacing.xs),
                    itemBuilder: (BuildContext context, int index) {
                      final RtoGuideSectionItem step = content.steps[index];
                      return AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(step.title, style: textTheme.titleSmall),
                            const SizedBox(height: 4),
                            Text(step.detail, style: textTheme.bodySmall),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Important Instructions
                  SectionHeader(title: l10n.importantInstructionsTitle),
                  const SizedBox(height: AppSpacing.xs),
                  AppCard(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      children: content.instructions.map((String rule) {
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
                                child: Text(rule, style: textTheme.bodyMedium),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Official Parivahan & Gujarat Transport Links
                  SectionHeader(title: l10n.officialPortalsTitle),
                  const SizedBox(height: AppSpacing.xs),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: content.portals.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (BuildContext context, int index) {
                      final RtoOfficialPortalLink portal =
                          content.portals[index];
                      return AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                StatusBadge(
                                  label: portal.scopeBadge,
                                  tone: StatusBadgeTone.info,
                                ),
                                const Spacer(),
                                Text(
                                  portal.url,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.accent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(portal.title, style: textTheme.titleSmall),
                            const SizedBox(height: 2),
                            Text(portal.subtitle, style: textTheme.bodySmall),
                            const SizedBox(height: AppSpacing.sm),
                            AppButton(
                              label: l10n.openPortalAction,
                              icon: Icons.open_in_new_rounded,
                              variant: AppButtonVariant.secondary,
                              onPressed: () =>
                                  _openOfficialPortal(context, portal),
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
        ),
      ),
    );
  }
}
