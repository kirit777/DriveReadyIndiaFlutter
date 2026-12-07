import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/status_badge.dart';
import 'widgets/onboarding_illustration.dart';

class _OnboardingSlideContent {
  const _OnboardingSlideContent({
    required this.title,
    required this.description,
    required this.badge,
  });

  final String title;
  final String description;
  final String badge;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToSetup() {
    context.go(AppRoutes.setup);
  }

  void _onNextPressed() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: AppDurations.normal,
        curve: Curves.easeOutCubic,
      );
    } else {
      _goToSetup();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final List<_OnboardingSlideContent> slides = <_OnboardingSlideContent>[
      _OnboardingSlideContent(
        title: l10n.onboardingTitle1,
        description: l10n.onboardingDesc1,
        badge: '01 • Road Signs & Rules',
      ),
      _OnboardingSlideContent(
        title: l10n.onboardingTitle2,
        description: l10n.onboardingDesc2,
        badge: '02 • Smart MCQ Practice',
      ),
      _OnboardingSlideContent(
        title: l10n.onboardingTitle3,
        description: l10n.onboardingDesc3,
        badge: '03 • RTO Exam Simulation',
      ),
    ];

    final bool isLastPage = _currentPage == slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  StatusBadge(
                    label: l10n.offlineReadyBadge,
                    tone: StatusBadgeTone.success,
                    icon: Icons.offline_pin_rounded,
                  ),
                  if (!isLastPage)
                    TextButton(
                      onPressed: _goToSetup,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          AppAccessibility.minTapTarget,
                          AppAccessibility.minTapTarget,
                        ),
                      ),
                      child: Text(
                        l10n.skipAction,
                        style: textTheme.labelLarge?.copyWith(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: AppAccessibility.minTapTarget),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (int index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (BuildContext context, int index) {
                  final _OnboardingSlideContent slide = slides[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            OnboardingIllustration(stepIndex: index),
                            const SizedBox(height: AppSpacing.xl),
                            StatusBadge(
                              label: slide.badge,
                              tone: StatusBadgeTone.info,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(slide.title, style: textTheme.headlineMedium),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              slide.description,
                              style: textTheme.bodyLarge?.copyWith(
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(slides.length, (int i) {
                        final bool active = i == _currentPage;
                        return AnimatedContainer(
                          duration: AppDurations.normal,
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 8,
                          width: active ? 28 : 8,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.accent
                                : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder),
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: isLastPage
                          ? l10n.getStartedAction
                          : l10n.nextAction,
                      icon: isLastPage
                          ? Icons.check_circle_outline_rounded
                          : Icons.arrow_forward_rounded,
                      variant: isLastPage
                          ? AppButtonVariant.accent
                          : AppButtonVariant.primary,
                      onPressed: _onNextPressed,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
