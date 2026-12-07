import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/learning_models.dart';
import '../../data/repositories/learning_repository.dart';
import 'widgets/indian_traffic_sign_widget.dart';

class TrafficSignExplorerScreen extends ConsumerStatefulWidget {
  const TrafficSignExplorerScreen({super.key});

  @override
  ConsumerState<TrafficSignExplorerScreen> createState() =>
      _TrafficSignExplorerScreenState();
}

class _TrafficSignExplorerScreenState
    extends ConsumerState<TrafficSignExplorerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        title: Text(l10n.trafficSignExplorerTitle),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.signFlashcards),
            icon: const Icon(Icons.style_rounded, size: 18),
            label: Text(l10n.flashcardModeTitle),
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
          data: (List<TrafficSignItem> signs) {
            final String q = _searchQuery.trim().toLowerCase();
            final List<TrafficSignItem> filtered = signs.where((
              TrafficSignItem item,
            ) {
              final bool matchesFilter = switch (_filter) {
                'mandatory' => item.category == SignCategory.mandatory,
                'cautionary' => item.category == SignCategory.cautionary,
                'informatory' => item.category == SignCategory.informatory,
                'favorites' => item.isBookmarked,
                _ => true,
              };
              if (!matchesFilter) {
                return false;
              }
              if (q.isEmpty) {
                return true;
              }
              return item.name.toLowerCase().contains(q) ||
                  item.code.toLowerCase().contains(q) ||
                  item.meaning.toLowerCase().contains(q);
            }).toList();

            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      children: <Widget>[
                        TextField(
                          controller: _searchController,
                          onChanged: (String val) {
                            setState(() {
                              _searchQuery = val;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: l10n.searchSignsHint,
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
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: filters.length,
                            separatorBuilder:
                                (BuildContext context, int index) =>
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
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Padding(
                            padding: AppSpacing.screenPadding,
                            child: EmptyStateView(
                              title: l10n.noMatchingSignsTitle,
                              subtitle: l10n.noMatchingSignsSubtitle,
                              icon: Icons.signpost_outlined,
                              actionLabel: l10n.filterAll,
                              onAction: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _filter = 'all';
                                });
                              },
                            ),
                          ),
                        )
                      : LayoutBuilder(
                          builder: (
                            BuildContext context,
                            BoxConstraints constraints,
                          ) {
                            final int crossAxisCount =
                                constraints.maxWidth >= 640 ? 3 : 2;
                            return GridView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md,
                                AppSpacing.xs,
                                AppSpacing.md,
                                AppSpacing.xxl,
                              ),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    mainAxisSpacing: AppSpacing.sm,
                                    crossAxisSpacing: AppSpacing.sm,
                                    childAspectRatio: 0.84,
                                  ),
                              itemCount: filtered.length,
                              itemBuilder: (BuildContext context, int index) {
                                final TrafficSignItem sign = filtered[index];
                                return AppCard(
                                  padding: AppSpacing.cardPadding,
                                  onTap: () => context.push(
                                    '/learn/signs/${sign.id}',
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          StatusBadge(
                                            label: sign.code,
                                            tone: switch (sign.category) {
                                              SignCategory.mandatory =>
                                                StatusBadgeTone.danger,
                                              SignCategory.cautionary =>
                                                StatusBadgeTone.warning,
                                              SignCategory.informatory =>
                                                StatusBadgeTone.info,
                                            },
                                          ),
                                          SizedBox(
                                            width: 36,
                                            height: 36,
                                            child: IconButton(
                                              padding: EdgeInsets.zero,
                                              iconSize: 20,
                                              tooltip: 'Favorite',
                                              onPressed: () =>
                                                  _toggleBookmark(sign),
                                              icon: Icon(
                                                sign.isBookmarked
                                                    ? Icons.favorite_rounded
                                                    : Icons
                                                          .favorite_border_rounded,
                                                color: sign.isBookmarked
                                                    ? AppColors.danger
                                                    : null,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Expanded(
                                        child: Center(
                                          child: IndianTrafficSignWidget(
                                            signId: sign.id,
                                            category: sign.category,
                                            size: 76,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        sign.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleSmall,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
