import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/presentation/screens/welcome_screen.dart';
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
    initialLocation: '/welcome',
    refreshListenable: _AuthRefreshNotifier(),
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final isOnWelcome = state.uri.toString() == '/welcome';

      if (session == null && !isOnWelcome) return '/welcome';
      if (session != null && isOnWelcome) return '/dashboard';
      return null;
    },
    routes: [
      // ── Auth (no bottom nav) ──
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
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
