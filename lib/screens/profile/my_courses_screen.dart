// my_courses_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/providers/course_provider.dart';
import 'package:internee_lms/utils/app_theme.dart';

class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key});

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    // Course data is already available from CourseProvider.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // no-op
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final cp = context.watch<CourseProvider>();

    final enrolled = cp.all
        .where((c) => user?.enrolledCourses.contains(c.id) ?? false)
        .toList();
    final completed = cp.all
        .where((c) => user?.completedCourses.contains(c.id) ?? false)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Courses'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: [
            Tab(text: 'In Progress (${enrolled.length})'),
            Tab(text: 'Completed (${completed.length})'),
          ],
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _CourseList(courses: enrolled, user: user, showProgress: true),
          _CourseList(courses: completed, user: user, showProgress: false),
        ],
      ),
    );
  }
}

class _CourseList extends StatelessWidget {
  final List courses;
  final dynamic user;
  final bool showProgress;
  const _CourseList(
      {required this.courses, required this.user, required this.showProgress});

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.school_outlined, size: 60, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text('No courses yet',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => context.go('/courses'),
              child: const Text('Browse Courses'),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final course = courses[i];
        final progress = (user?.courseProgress[course.id] ?? 0.0).toDouble();
        return GestureDetector(
          onTap: () => context.push('/courses/${course.id}'),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: course.thumbnail.isNotEmpty
                      ? Image.network(course.thumbnail,
                          width: 70,
                          height: 70,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                                width: 70,
                                height: 70,
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                child: const Icon(Icons.play_circle,
                                    color: AppTheme.primaryColor, size: 30),
                              ))
                      : Container(
                          width: 70,
                          height: 70,
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          child: const Icon(Icons.play_circle,
                              color: AppTheme.primaryColor, size: 30),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(course.instructor,
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                      if (showProgress) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${progress.round()}%',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearPercentIndicator(
                          lineHeight: 5,
                          percent: (progress / 100).clamp(0, 1),
                          progressColor: AppTheme.primaryColor,
                          backgroundColor: const Color(0xFFE2E8F0),
                          padding: EdgeInsets.zero,
                          barRadius: const Radius.circular(10),
                        ),
                      ] else
                        const Row(
                          children: [
                            Icon(Icons.check_circle,
                                color: AppTheme.secondaryColor, size: 16),
                            SizedBox(width: 4),
                            Text('Completed',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.secondaryColor,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
