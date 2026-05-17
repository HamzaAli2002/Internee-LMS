import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:internee_lms/firebase_options.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/providers/course_provider.dart';
import 'package:internee_lms/providers/quiz_provider.dart';
import 'package:internee_lms/utils/app_theme.dart';
import 'package:internee_lms/screens/auth/login_screen.dart';
import 'package:internee_lms/screens/auth/register_screen.dart';
import 'package:internee_lms/screens/splash_screen.dart';
import 'package:internee_lms/screens/shell_screen.dart';
import 'package:internee_lms/screens/home/home_screen.dart';
import 'package:internee_lms/screens/courses/courses_screen.dart';
import 'package:internee_lms/screens/courses/course_detail_screen.dart';
import 'package:internee_lms/screens/courses/lesson_screen.dart';
import 'package:internee_lms/screens/quiz/quiz_screen.dart';
import 'package:internee_lms/screens/quiz/quiz_result_screen.dart';
import 'package:internee_lms/screens/profile/profile_screen.dart';
import 'package:internee_lms/screens/certificates/certificates_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const InterneeApp());
}

class InterneeApp extends StatefulWidget {
  const InterneeApp({super.key});
  @override
  State<InterneeApp> createState() => _InterneeAppState();
}

class _InterneeAppState extends State<InterneeApp> {
  late final AuthProvider _auth;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _auth = AuthProvider();
    _router = GoRouter(
      initialLocation: '/splash',
      refreshListenable: _auth,
      redirect: (ctx, state) {
        final loc = state.matchedLocation;
        final loggedIn = _auth.isAuth;
        final isLoading = _auth.loading;
        final onAuth = loc == '/login' || loc == '/register';
        final onSplash = loc == '/splash';

        // Splash screen handles its own navigation
        if (onSplash) return null;

        // Firebase still loading — stay on splash
        if (isLoading) return '/splash';

        // Not logged in → go to login
        if (!loggedIn && !onAuth) return '/login';

        // Already logged in → go to home
        if (loggedIn && onAuth) return '/home';

        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (_, __) => const SplashScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (_, __) => const RegisterScreen(),
        ),
        ShellRoute(
          builder: (_, __, child) => ShellScreen(child: child),
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, __) => const HomeScreen(),
            ),
            GoRoute(
              path: '/courses',
              builder: (_, __) => const CoursesScreen(),
            ),
            GoRoute(
              path: '/profile',
              builder: (_, __) => const ProfileScreen(),
            ),
            GoRoute(
              path: '/certificates',
              builder: (_, __) => const CertificatesScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/course/:id',
          builder: (_, s) => CourseDetailScreen(id: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/course/:id/lesson/:lid',
          builder: (_, s) => LessonScreen(
            courseId: s.pathParameters['id']!,
            lessonId: s.pathParameters['lid']!,
          ),
        ),
        GoRoute(
          path: '/quiz/:id',
          builder: (_, s) => QuizScreen(courseId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/quiz-result',
          builder: (_, s) {
            final e = s.extra as Map<String, dynamic>;
            return QuizResultScreen(
              attempt: e['attempt'] as dynamic,
              courseId: e['courseId'] as String,
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider(create: (_) => CourseProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
      ],
      child: MaterialApp.router(
        title: 'Internee LMS',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: _router,
      ),
    );
  }
}
