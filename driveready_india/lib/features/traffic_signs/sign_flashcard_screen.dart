import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/learning_models.dart';
import '../../data/repositories/learning_repository.dart';
import 'widgets/indian_traffic_sign_widget.dart';

class SignFlashcardScreen extends ConsumerStatefulWidget {
  const SignFlashcardScreen({super.key});

  @override
  ConsumerState<SignFlashcardScreen> createState() =>
      _SignFlashcardScreenState();
}

class _SignFlashcardScreenState extends ConsumerState<SignFlashcardScreen> {
  int _index = 0;
  bool _isRevealed = false;
  String _filter = 'all';
  List<String>? _shuffledIds;
  final Set<String> _masteredSignIds = <String>{};

  List<TrafficSignItem> _orderedSigns(List<TrafficSignItem> raw) {
    final List<TrafficSignItem> filtered = raw.where((TrafficSignItem s) {
      return switch (_filter) {
        'mandatory' => s.category == SignCategory.mandatory,
        'cautionary' => s.category == SignCategory.cautionary,
        'informatory' => s.category == SignCategory.informatory,
        'favorites' => s.isBookmarked,
        _ => true,
      };
    }).toList();

    if (_shuffledIds == null) {
      return filtered;
    }
    final Map<String, TrafficSignItem> byId = <String, TrafficSignItem>{
      for (final TrafficSignItem s in filtered) s.id: s,
    };
    final List<TrafficSignItem> result = <TrafficSignItem>[];
    for (final String id in _shuffledIds!) {
      final TrafficSignItem? item = byId.remove(id);
      if (item != null) {
        result.add(item);
      }
    }
    result.addAll(byId.values);
    return result;
  }

  void _shuffle(List<TrafficSignItem> signs) {
    final List<String> ids = signs.map((TrafficSignItem s) => s.id).toList()
      ..shuffle(math.Random());
    setState(() {
      _shuffledIds = ids;
      _index = 0;
      _isRevealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<TrafficSignItem>> signsAsync = ref.watch(
      trafficSignsProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final List<({String key, String label})> filters =
        <({String key, String label})>[
          (key: 'all', label: l10n.filterAll),
          (key: 'mandatory', label: l10n.filterMandatory),
          (key: 'cautionary', label: l10n.filterCautionary),
          (key: 'informatory', label: l10n.filterInformatory),
          (key: 'favorites', label: l10n.filterFavorites),
        ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.flashcardModeTitle),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Center(
              child: StatusBadge(
                label: '${l10n.masteredLabel}: ${_masteredSignIds.length}',
                tone: StatusBadgeTone.success,
                icon: Icons.check_circle_rounded,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: signsAsync.when(
          loading: () => LoadingStateView(message: l10n.loadingMessage),
          error: (Object err, StackTrace st) => Center(
            child: EmptyStateView(
              title: l10n.emptyStateDefaultTitle,
              subtitle: err.toString(),
            ),
          ),
          data: (List<TrafficSignItem> rawSigns) {
            final List<TrafficSignItem> signs = _orderedSigns(rawSigns);

            return Padding(
              padding: AppSpacing.screenPadding,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: filters.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(width: AppSpacing.xs),
                          itemBuilder: (BuildContext context, int index) {
                            final ({String key, String label}) f =
                                filters[index];
                            final bool selected = _filter == f.key;
                            return ChoiceChip(
                              label: Text(f.label),
                              selected: selected,
                              onSelected: (_) {
                                setState(() {
                                  _filter = f.key;
                                  _index = 0;
                                  _isRevealed = false;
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
                      const SizedBox(height: AppSpacing.sm),
                      if (signs.isEmpty)
                        Expanded(
                          child: Center(
                            child: EmptyStateView(
                              title: l10n.noMatchingSignsTitle,
                              subtitle: l10n.noMatchingSignsSubtitle,
                              actionLabel: l10n.filterAll,
                              onAction: () {
                                setState(() {
                                  _filter = 'all';
                                  _index = 0;
                                });
                              },
                            ),
                          ),
                        )
                      else ...<Widget>[
                        Builder(
                          builder: (BuildContext context) {
                            final int safeIndex = _index.clamp(
                              0,
                              signs.length - 1,
                            );
                            final TrafficSignItem current = signs[safeIndex];
                            final bool isMastered = _masteredSignIds.contains(
                              current.id,
                            );

                            return Expanded(
                              child: Column(
                                children: <Widget>[
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      StatusBadge(
                                        label:
                                            '${safeIndex + 1} / ${signs.length}',
                                        tone: StatusBadgeTone.info,
                                      ),
                                      TextButton.icon(
                                        onPressed: () => _shuffle(signs),
                                        icon: const Icon(
                                          Icons.shuffle_rounded,
                                          size: 18,
                                        ),
                                        label: Text(l10n.shuffleAction),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Expanded(
                                    child: AnimatedSwitcher(
                                      duration: AppDurations.normal,
                                      child: AppCard(
                                        key: ValueKey<String>(
                                          '${current.id}_$_isRevealed',
                                        ),
                                        padding: AppSpacing.cardPaddingLarge,
                                        onTap: () {
                                          setState(() {
                                            _isRevealed = !_isRevealed;
                                          });
                                        },
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: <Widget>[
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: <Widget>[
                                                StatusBadge(
                                                  label: current.code,
                                                  tone: StatusBadgeTone.neutral,
                                                ),
                                                IconButton(
                                                  onPressed: () async {
                                                    await ref
                                                        .read(
                                                          learningRepositoryProvider,
                                                        )
                                                        .toggleSignBookmark(
                                                          signId: current.id,
                                                          isBookmarked: !current
                                                              .isBookmarked,
                                                        );
                                                    ref.invalidate(
                                                      trafficSignsProvider,
                                                    );
                                                  },
                                                  icon: Icon(
                                                    current.isBookmarked
                                                        ? Icons.favorite_rounded
                                                        : Icons
                                                              .favorite_border_rounded,
                                                    color: current.isBookmarked
                                                        ? AppColors.danger
                                                        : null,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const Spacer(),
                                            IndianTrafficSignWidget(
                                              signId: current.id,
                                              category: current.category,
                                              size: 132,
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.md,
                                            ),
                                            if (_isRevealed) ...<Widget>[
                                              Text(
                                                current.name,
                                                textAlign: TextAlign.center,
                                                style: textTheme.headlineSmall,
                                              ),
                                              const SizedBox(
                                                height: AppSpacing.xs,
                                              ),
                                              Text(
                                                current.meaning,
                                                textAlign: TextAlign.center,
                                                style: textTheme.bodyMedium,
                                              ),
                                            ] else ...<Widget>[
                                              StatusBadge(
                                                label: l10n.tapToFlipHint,
                                                tone: StatusBadgeTone.info,
                                                icon: Icons.touch_app_rounded,
                                              ),
                                            ],
                                            const Spacer(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  if (_isRevealed) ...<Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () {
                                              setState(() {
                                                _masteredSignIds.remove(
                                                  current.id,
                                                );
                                                if (safeIndex <
                                                    signs.length - 1) {
                                                  _index = safeIndex + 1;
                                                  _isRevealed = false;
                                                }
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.refresh_rounded,
                                              size: 18,
                                            ),
                                            label: Text(
                                              l10n.stillLearningLabel,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () {
                                              setState(() {
                                                _masteredSignIds.add(
                                                  current.id,
                                                );
                                                if (safeIndex <
                                                    signs.length - 1) {
                                                  _index = safeIndex + 1;
                                                  _isRevealed = false;
                                                }
                                              });
                                            },
                                            icon: Icon(
                                              isMastered
                                                  ? Icons.check_circle_rounded
                                                  : Icons
                                                        .check_circle_outline_rounded,
                                              size: 18,
                                              color: AppColors.accent,
                                            ),
                                            label: Text(l10n.masteredLabel),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                  ],
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: AppButton(
                                          label: l10n.previousAction,
                                          icon: Icons.arrow_back_rounded,
                                          variant: AppButtonVariant.secondary,
                                          onPressed: safeIndex > 0
                                              ? () {
                                                  setState(() {
                                                    _index = safeIndex - 1;
                                                    _isRevealed = false;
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
                                          variant: AppButtonVariant.accent,
                                          onPressed:
                                              safeIndex < signs.length - 1
                                              ? () {
                                                  setState(() {
                                                    _index = safeIndex + 1;
                                                    _isRevealed = false;
                                                  });
                                                }
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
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
