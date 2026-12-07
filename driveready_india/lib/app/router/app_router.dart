import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/mock_test_models.dart';
import '../../data/models/practice_models.dart';
import '../../features/bookmarks/bookmarks_notebook_screen.dart';
import '../../features/daily_challenge/daily_challenge_screen.dart';
import '../../features/home/home_dashboard_screen.dart';
import '../../features/home/main_shell_screen.dart';
import '../../features/home/tab_overview_screen.dart';
import '../../features/learning/learning_hub_screen.dart';
import '../../features/learning/topic_detail_screen.dart';
import '../../features/mock_test/mock_exam_screen.dart';
import '../../features/mock_test/mock_test_hub_screen.dart';
import '../../features/mock_test/mock_test_result_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/setup_preferences_screen.dart';
import '../../features/practice/practice_hub_screen.dart';
import '../../features/practice/practice_session_screen.dart';
import '../../features/practice/practice_summary_screen.dart';
import '../../features/progress/progress_analytics_screen.dart';
import '../../features/revision/quick_revision_screen.dart';
import '../../features/rto_guide/rto_guide_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/traffic_signs/sign_detail_screen.dart';
import '../../features/traffic_signs/sign_flashcard_screen.dart';
import '../../features/traffic_signs/traffic_sign_explorer_screen.dart';
import '../localization/generated/app_localizations.dart';
import 'app_routes.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (BuildContext context, GoRouterState state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (BuildContext context, GoRouterState state) {
          return const OnboardingScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.setup,
        name: 'setup',
        builder: (BuildContext context, GoRouterState state) {
          return const SetupPreferencesScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.analytics,
        name: 'analytics',
        builder: (BuildContext context, GoRouterState state) {
          return const ProgressAnalyticsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.dailyChallenge,
        name: 'dailyChallenge',
        builder: (BuildContext context, GoRouterState state) {
          return const DailyChallengeScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.quickRevision,
        name: 'quickRevision',
        builder: (BuildContext context, GoRouterState state) {
          return const QuickRevisionScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.bookmarksNotebook,
        name: 'bookmarksNotebook',
        builder: (BuildContext context, GoRouterState state) {
          final String section =
              state.uri.queryParameters['section'] ?? 'wrong';
          return BookmarksNotebookScreen(initialSection: section);
        },
      ),
      GoRoute(
        path: AppRoutes.rtoGuide,
        name: 'rtoGuide',
        builder: (BuildContext context, GoRouterState state) {
          return const RtoGuideScreen();
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (BuildContext context, GoRouterState state) {
                  return const HomeDashboardScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.learn,
                name: 'learn',
                builder: (BuildContext context, GoRouterState state) {
                  return const LearningHubScreen();
                },
                routes: <RouteBase>[
                  GoRoute(
                    path: 'topic/:topicId',
                    name: 'topicDetail',
                    builder: (BuildContext context, GoRouterState state) {
                      final String topicId =
                          state.pathParameters['topicId'] ?? '';
                      return TopicDetailScreen(topicId: topicId);
                    },
                  ),
                  GoRoute(
                    path: 'signs',
                    name: 'trafficSigns',
                    builder: (BuildContext context, GoRouterState state) {
                      return const TrafficSignExplorerScreen();
                    },
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'flashcards',
                        name: 'signFlashcards',
                        builder: (BuildContext context, GoRouterState state) {
                          return const SignFlashcardScreen();
                        },
                      ),
                      GoRoute(
                        path: ':signId',
                        name: 'signDetail',
                        builder: (BuildContext context, GoRouterState state) {
                          final String signId =
                              state.pathParameters['signId'] ?? '';
                          return SignDetailScreen(signId: signId);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.practice,
                name: 'practice',
                builder: (BuildContext context, GoRouterState state) {
                  return const PracticeHubScreen();
                },
                routes: <RouteBase>[
                  GoRoute(
                    path: 'session',
                    name: 'practiceSession',
                    builder: (BuildContext context, GoRouterState state) {
                      final PracticeSessionConfig config =
                          (state.extra as PracticeSessionConfig?) ??
                          const PracticeSessionConfig(
                            mode: PracticeMode.random,
                            title: 'Random MCQ Practice',
                            questionCount: 10,
                          );
                      return PracticeSessionScreen(config: config);
                    },
                  ),
                  GoRoute(
                    path: 'summary',
                    name: 'practiceSummary',
                    builder: (BuildContext context, GoRouterState state) {
                      final PracticeSessionResult result =
                          state.extra! as PracticeSessionResult;
                      return PracticeSummaryScreen(result: result);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.mockTest,
                name: 'mockTest',
                builder: (BuildContext context, GoRouterState state) {
                  return const MockTestHubScreen();
                },
                routes: <RouteBase>[
                  GoRoute(
                    path: 'exam',
                    name: 'mockTestExam',
                    builder: (BuildContext context, GoRouterState state) {
                      final MockTestConfig config =
                          (state.extra as MockTestConfig?) ??
                          const MockTestConfig(
                            stateCode: 'GJ',
                            stateName: 'Gujarat',
                            questionCount: 15,
                            durationMinutes: 10,
                            passingPercent: 60,
                          );
                      return MockExamScreen(config: config);
                    },
                  ),
                  GoRoute(
                    path: 'result',
                    name: 'mockTestResult',
                    builder: (BuildContext context, GoRouterState state) {
                      final MockTestAttemptResult result =
                          state.extra! as MockTestAttemptResult;
                      return MockTestResultScreen(result: result);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (BuildContext context, GoRouterState state) {
                  final AppLocalizations l10n = AppLocalizations.of(context);
                  return TabOverviewScreen(
                    title: l10n.navProfile,
                    subtitle:
                        'Manage your selected Indian state, language, dark/light appearance, and offline study preferences.',
                    badgeLabel: 'Profile & Settings',
                    icon: Icons.person_rounded,
                    showQuickPreferences: true,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
