import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/auth_screen.dart';
import '../../features/auth/presentation/screens/curriculum_info_screen.dart';
import '../../features/auth/presentation/screens/culture_info_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/courses/presentation/screens/course_selection_screen.dart';
import '../../features/courses/presentation/screens/course_curriculum_screen.dart';
import '../../features/courses/presentation/screens/assessment_screen.dart';
import '../../features/courses/presentation/screens/module_lessons_screen.dart';
import '../../features/courses/presentation/screens/lesson_screen.dart';
import '../../features/quiz/presentation/screens/weekly_activities_screen.dart';
import '../../features/quiz/presentation/screens/quiz_screen.dart';
import '../../features/speaking/presentation/screens/speaking_practice_screen.dart';
import '../../features/tasks/presentation/screens/tasks_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../widgets/bottom_nav_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Listens to Supabase auth changes and notifies GoRouter to re-evaluate redirects.
class _AuthRefreshNotifier extends ChangeNotifier {
  late final StreamSubscription<AuthState> _sub;

  _AuthRefreshNotifier() {
    _sub = Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: _AuthRefreshNotifier(),
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final path = state.uri.toString();
      final isOnSplash = path == '/splash';
      final isOnAuth = path == '/auth';
      final isOnCurriculumInfo = path == '/curriculum-info';
      final isOnCultureInfo = path == '/culture-info';

      // If authenticated and on splash or auth → go to dashboard
      if (session != null && (isOnSplash || isOnAuth)) return '/dashboard';
      // If not authenticated and not on splash, auth, or info screens → go to auth
      if (session == null && !isOnSplash && !isOnAuth && !isOnCurriculumInfo && !isOnCultureInfo) return '/auth';
      return null;
    },
    routes: [
      // ── Splash (no nav) ──
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // ── Auth (no nav) ──
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),

      // ── Curriculum Info (no nav, accessible from splash) ──
      GoRoute(
        path: '/curriculum-info',
        builder: (context, state) => const CurriculumInfoScreen(),
      ),

      // ── Culture Info (no nav, accessible from splash) ──
      GoRoute(
        path: '/culture-info',
        builder: (context, state) => const CultureInfoScreen(),
      ),

      // ── Main App Shell (with bottom nav) ──
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => BottomNavShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/courses',
            builder: (context, state) => const CourseSelectionScreen(),
            routes: [
              GoRoute(
                path: 'curriculum/:courseId',
                builder: (context, state) {
                  final courseId = state.pathParameters['courseId'] ?? '';
                  return CourseCurriculumScreen(courseId: courseId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/tasks',
            builder: (context, state) => const TasksScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      // ── Full-screen routes (no bottom nav) ──
      GoRoute(
        path: '/activities',
        builder: (context, state) => const WeeklyActivitiesScreen(),
      ),
      GoRoute(
        path: '/speaking',
        builder: (context, state) => const SpeakingPracticeScreen(),
      ),
      GoRoute(
        path: '/quiz/:quizType',
        builder: (context, state) {
          final quizType = state.pathParameters['quizType'] ?? 'reading';
          return QuizScreen(quizType: quizType);
        },
      ),
      GoRoute(
        path: '/assessment',
        builder: (context, state) => const AssessmentScreen(),
      ),
      GoRoute(
        path: '/module/:moduleId',
        builder: (context, state) {
          final moduleId = state.pathParameters['moduleId'] ?? '';
          final title = state.uri.queryParameters['title'] ?? 'Module';
          return ModuleLessonsScreen(
              moduleId: moduleId, moduleTitle: title);
        },
      ),
      GoRoute(
        path: '/lesson/:lessonId',
        builder: (context, state) {
          final lessonId = state.pathParameters['lessonId'] ?? '';
          return LessonScreen(lessonId: lessonId);
        },
      ),
    ],
  );
}
