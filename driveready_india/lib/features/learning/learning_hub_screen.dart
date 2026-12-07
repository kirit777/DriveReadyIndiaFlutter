import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/learning_models.dart';
import '../../data/repositories/learning_repository.dart';

class LearningHubScreen extends ConsumerStatefulWidget {
  const LearningHubScreen({super.key});

  @override
  ConsumerState<LearningHubScreen> createState() => _LearningHubScreenState();
}

class _LearningHubScreenState extends ConsumerState<LearningHubScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  static const List<String> _categories = <String>[
    'All',
    'Traffic Signs',
    'Signals & Markings',
    'Driving Rules',
    'Safety & Emergency',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<LearningTopicItem>> topicsAsync = ref.watch(
      learningTopicsProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.learningCentreTitle),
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
        child: topicsAsync.when(
          loading: () => LoadingStateView(message: l10n.loadingMessage),
          error: (Object error, StackTrace stack) => Center(
            child: Padding(
              padding: AppSpacing.screenPadding,
              child: EmptyStateView(
                title: l10n.emptyStateDefaultTitle,
                subtitle: error.toString(),
                icon: Icons.error_outline_rounded,
              ),
            ),
          ),
          data: (List<LearningTopicItem> topics) {
            final String q = _searchQuery.trim().toLowerCase();
            final List<LearningTopicItem> filtered = topics.where((
              LearningTopicItem item,
            ) {
              final bool matchesCat =
                  _selectedCategory == 'All' ||
                  item.category == _selectedCategory;
              if (!matchesCat) {
                return false;
              }
              if (q.isEmpty) {
                return true;
              }
              return item.title.toLowerCase().contains(q) ||
                  item.summary.toLowerCase().contains(q) ||
                  item.explanation.toLowerCase().contains(q);
            }).toList();

            final int completedCount = topics
                .where((LearningTopicItem t) => t.isCompleted)
                .length;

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
                      // Featured Traffic Sign Explorer Card
                      Container(
                        width: double.infinity,
                        padding: AppSpacing.cardPaddingLarge,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: AppRadii.borderRadiusLg,
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withValues(
                                      alpha: 0.16,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.sm,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.signpost_rounded,
                                    color: AppColors.accent,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        l10n.trafficSignExplorerTitle,
                                        style: textTheme.titleMedium?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        l10n.trafficSignExplorerSub,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: AppButton(
                                    label: l10n.openSignLibraryAction,
                                    icon: Icons.grid_view_rounded,
                                    variant: AppButtonVariant.accent,
                                    onPressed: () =>
                                        context.push(AppRoutes.trafficSigns),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: AppButton(
                                    label: l10n.flashcardModeTitle,
                                    icon: Icons.style_rounded,
                                    variant: AppButtonVariant.secondary,
                                    onPressed: () =>
                                        context.push(AppRoutes.signFlashcards),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Search Bar
                      TextField(
                        controller: _searchController,
                        onChanged: (String val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: l10n.searchTopicsHint,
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

                      // Category Filter Chips
                      SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(width: AppSpacing.xs),
                          itemBuilder: (BuildContext context, int index) {
                            final String cat = _categories[index];
                            final bool selected = _selectedCategory == cat;
                            return ChoiceChip(
                              label: Text(
                                cat == 'All' ? l10n.filterAll : cat,
                              ),
                              selected: selected,
                              onSelected: (_) {
                                setState(() {
                                  _selectedCategory = cat;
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
                      const SizedBox(height: AppSpacing.md),

                      SectionHeader(
                        title:
                            '${l10n.learningCentreTitle} ($completedCount/${topics.length})',
                      ),
                      const SizedBox(height: AppSpacing.xs),

                      if (filtered.isEmpty)
                        EmptyStateView(
                          title: l10n.noMatchingTopicsTitle,
                          subtitle: l10n.noMatchingTopicsSubtitle,
                          icon: Icons.search_off_rounded,
                          actionLabel: l10n.filterAll,
                          onAction: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                              _selectedCategory = 'All';
                            });
                          },
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filtered.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (BuildContext context, int index) {
                            final LearningTopicItem topic = filtered[index];
                            return AppCard(
                              padding: AppSpacing.cardPadding,
                              onTap: () => context.push(
                                '/learn/topic/${topic.id}',
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    width: 44,
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: topic.isCompleted
                                          ? AppColors.accent.withValues(
                                              alpha: 0.14,
                                            )
                                          : (isDark
                                                ? AppColors.darkSurfaceElevated
                                                : AppColors
                                                      .lightSurfaceElevated),
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.sm,
                                      ),
                                    ),
                                    child: Icon(
                                      topic.isCompleted
                                          ? Icons.check_circle_rounded
                                          : _iconForCategory(topic.category),
                                      color: topic.isCompleted
                                          ? AppColors.accent
                                          : AppColors.primary,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          children: <Widget>[
                                            StatusBadge(
                                              label: topic.category,
                                              tone: StatusBadgeTone.info,
                                            ),
                                            const Spacer(),
                                            if (topic.isCompleted)
                                              StatusBadge(
                                                label:
                                                    l10n.lessonCompletedBadge,
                                                tone: StatusBadgeTone.success,
                                                icon: Icons.check_rounded,
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          topic.title,
                                          style: textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          topic.summary,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            );
                          },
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

  IconData _iconForCategory(String category) {
    return switch (category) {
      'Traffic Signs' => Icons.signpost_rounded,
      'Signals & Markings' => Icons.traffic_rounded,
      'Driving Rules' => Icons.directions_car_rounded,
      _ => Icons.health_and_safety_rounded,
    };
  }
}
