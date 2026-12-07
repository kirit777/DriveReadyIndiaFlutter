import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/speak_text_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/learning_models.dart';
import '../../data/repositories/learning_repository.dart';
import 'widgets/indian_traffic_sign_widget.dart';

class SignDetailScreen extends ConsumerStatefulWidget {
  const SignDetailScreen({super.key, required this.signId});

  final String signId;

  @override
  ConsumerState<SignDetailScreen> createState() => _SignDetailScreenState();
}

class _SignDetailScreenState extends ConsumerState<SignDetailScreen> {
  late String _currentSignId;

  @override
  void initState() {
    super.initState();
    _currentSignId = widget.signId;
  }

  Future<void> _toggleBookmark(TrafficSignItem sign) async {
    await ref
        .read(learningRepositoryProvider)
        .toggleSignBookmark(
          signId: sign.id,
          isBookmarked: !sign.isBookmarked,
        );
    ref.invalidate(trafficSignsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<TrafficSignItem>> signsAsync = ref.watch(
      trafficSignsProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.trafficSignExplorerTitle)),
      body: SafeArea(
        child: signsAsync.when(
          loading: () => LoadingStateView(message: l10n.loadingMessage),
          error: (Object err, StackTrace st) => Center(
            child: EmptyStateView(
              title: l10n.emptyStateDefaultTitle,
              subtitle: err.toString(),
            ),
          ),
          data: (List<TrafficSignItem> signs) {
            final int currentIndex = signs.indexWhere(
              (TrafficSignItem s) => s.id == _currentSignId,
            );
            if (currentIndex < 0) {
              return Center(
                child: EmptyStateView(
                  title: l10n.noMatchingSignsTitle,
                  subtitle: l10n.noMatchingSignsSubtitle,
                ),
              );
            }
            final TrafficSignItem sign = signs[currentIndex];
            final String categoryLabel = switch (sign.category) {
              SignCategory.mandatory => l10n.filterMandatory,
              SignCategory.cautionary => l10n.filterCautionary,
              SignCategory.informatory => l10n.filterInformatory,
            };

            return SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AppCard(
                        padding: AppSpacing.cardPaddingLarge,
                        child: Column(
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                StatusBadge(
                                  label: '${sign.code} • $categoryLabel',
                                  tone: switch (sign.category) {
                                    SignCategory.mandatory =>
                                      StatusBadgeTone.danger,
                                    SignCategory.cautionary =>
                                      StatusBadgeTone.warning,
                                    SignCategory.informatory =>
                                      StatusBadgeTone.info,
                                  },
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    SpeakTextButton(
                                      textToRead:
                                          '${sign.name}. ${sign.meaning}. ${sign.explanation}',
                                      compact: true,
                                    ),
                                    IconButton(
                                      onPressed: () => _toggleBookmark(sign),
                                  icon: Icon(
                                    sign.isBookmarked
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    color: sign.isBookmarked
                                        ? AppColors.danger
                                        : null,
                                  ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            IndianTrafficSignWidget(
                              signId: sign.id,
                              category: sign.category,
                              size: 136,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              sign.name,
                              textAlign: TextAlign.center,
                              style: textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.signMeaningLabel,
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.accent,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs + 2),
                            Text(sign.meaning, style: textTheme.titleMedium),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.signExplanationLabel,
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.accent,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs + 2),
                            Text(sign.explanation, style: textTheme.bodyLarge),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppButton(
                              label: l10n.previousAction,
                              icon: Icons.arrow_back_rounded,
                              variant: AppButtonVariant.secondary,
                              onPressed: currentIndex > 0
                                  ? () {
                                      setState(() {
                                        _currentSignId =
                                            signs[currentIndex - 1].id;
                                      });
                                    }
                                  : null,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppButton(
                              label: l10n.nextAction,
                              icon: Icons.arrow_forward_rounded,
                              variant: AppButtonVariant.primary,
                              onPressed: currentIndex < signs.length - 1
                                  ? () {
                                      setState(() {
                                        _currentSignId =
                                            signs[currentIndex + 1].id;
                                      });
                                    }
                                  : null,
                            ),
                          ),
                        ],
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
