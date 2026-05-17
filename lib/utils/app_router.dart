import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/screens/splash_screen.dart';
import 'package:internee_lms/screens/auth/login_screen.dart';
import 'package:internee_lms/screens/auth/register_screen.dart';
import 'package:internee_lms/screens/main_shell.dart';
import 'package:internee_lms/screens/home/home_screen.dart';
import 'package:internee_lms/screens/courses/courses_screen.dart';
import 'package:internee_lms/screens/courses/course_detail_screen.dart';
import 'package:internee_lms/screens/courses/lesson_screen.dart';
import 'package:internee_lms/screens/quiz/quiz_screen.dart';
import 'package:internee_lms/screens/quiz/quiz_result_screen.dart';
import 'package:internee_lms/screens/profile/profile_screen.dart';
import 'package:internee_lms/screens/profile/my_courses_screen.dart';
import 'package:internee_lms/screens/certificates/certificates_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final isLoggedIn = authProvider.isAuth;
      final loc = state.matchedLocation;

      final isAuthRoute = loc == '/login' || loc == '/register';
      final isSplash = loc == '/splash';

      if (isSplash) return null;
      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/courses', builder: (_, __) => const CoursesScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
          GoRoute(
              path: '/certificates',
              builder: (_, __) => const CertificatesScreen()),
        ],
      ),
      GoRoute(
        path: '/courses/:courseId',
        builder: (context, state) => CourseDetailScreen(
          id: state.pathParameters['courseId']!,
        ),
      ),
      GoRoute(
        path: '/courses/:courseId/lesson/:lessonId',
        builder: (context, state) => LessonScreen(
          courseId: state.pathParameters['courseId']!,
          lessonId: state.pathParameters['lessonId']!,
        ),
      ),
      GoRoute(
        path: '/courses/:courseId/quiz/:quizId',
        builder: (context, state) => QuizScreen(
          courseId: state.pathParameters['courseId']!,
        ),
      ),
      GoRoute(
        path: '/quiz-result',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return QuizResultScreen(
            attempt: extra['attempt'],
            courseId: extra['courseId'] as String,
          );
        },
      ),
      GoRoute(
        path: '/my-courses',
        builder: (_, __) => const MyCoursesScreen(),
      ),
    ],
  );
}
