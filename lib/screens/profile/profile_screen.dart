import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/providers/course_provider.dart';
import 'package:internee_lms/models/models.dart';
import 'package:internee_lms/utils/app_theme.dart';
import 'package:internee_lms/widgets/widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cp = context.watch<CourseProvider>();
    final user = auth.user!;
    final w = MediaQuery.sizeOf(context).width;
    final pad = R.hPad(context);
    final enrolled =
        cp.all.where((c) => user.enrolledCourses.contains(c.id)).toList();
    final completed =
        cp.all.where((c) => user.completedCourses.contains(c.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: pad.copyWith(top: 20, bottom: 100),
        child: w >= 800
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    child: _ProfileCard(
                        user: user,
                        enrolled: enrolled.length,
                        completed: completed.length)),
                const SizedBox(width: 24),
                Expanded(
                    flex: 2,
                    child: _RightColumn(
                        user: user,
                        auth: auth,
                        enrolled: enrolled,
                        completed: completed,
                        cp: cp)),
              ])
            : Column(children: [
                _ProfileCard(
                    user: user,
                    enrolled: enrolled.length,
                    completed: completed.length),
                const SizedBox(height: 20),
                _RightColumn(
                    user: user,
                    auth: auth,
                    enrolled: enrolled,
                    completed: completed,
                    cp: cp),
              ]),
      ),
    );
  }
}

class _RightColumn extends StatelessWidget {
  final AppUser user;
  final AuthProvider auth;
  final List<Course> enrolled, completed;
  final CourseProvider cp;
  const _RightColumn(
      {required this.user,
      required this.auth,
      required this.enrolled,
      required this.completed,
      required this.cp});
  @override
  Widget build(BuildContext context) => Column(children: [
        _StatsRow(user: user, enrolled: enrolled, completed: completed),
        const SizedBox(height: 20),
        if (enrolled.isNotEmpty) ...[
          _CourseProgress(enrolled: enrolled, user: user),
          const SizedBox(height: 20),
        ],
        _MenuSection(auth: auth, user: user, cp: cp),
      ]);
}

class _ProfileCard extends StatelessWidget {
  final AppUser user;
  final int enrolled, completed;
  const _ProfileCard(
      {required this.user, required this.enrolled, required this.completed});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(children: [
        CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white24,
                child: Text(
                    user.fullName.isEmpty
                        ? 'U'
                        : user.fullName[0].toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800)))
            .animate()
            .scale(
                begin: const Offset(0.5, 0.5),
                duration: 600.ms,
                curve: Curves.elasticOut),
        const SizedBox(height: 12),
        Text(user.fullName,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800))
            .animate(delay: 100.ms)
            .fadeIn()
            .slideY(begin: 0.3),
        Text(user.email,
                style: const TextStyle(color: Colors.white70, fontSize: 13))
            .animate(delay: 150.ms)
            .fadeIn(),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
            const SizedBox(width: 6),
            Text('${user.points} Points',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
          ]),
        ).animate(delay: 200.ms).fadeIn().scale(begin: const Offset(0.8, 0.8)),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _MiniStat('Enrolled', '$enrolled', Icons.school_outlined),
          Container(width: 1, height: 36, color: Colors.white30),
          _MiniStat('Completed', '$completed', Icons.check_circle_outline),
          Container(width: 1, height: 36, color: Colors.white30),
          _MiniStat('Completion', '${user.completionPct}%', Icons.trending_up),
        ]).animate(delay: 250.ms).fadeIn(),
      ]),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _MiniStat(this.label, this.value, this.icon);
  @override
  Widget build(BuildContext context) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ]);
}

class _StatsRow extends StatelessWidget {
  final AppUser user;
  final List<Course> enrolled, completed;
  const _StatsRow(
      {required this.user, required this.enrolled, required this.completed});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeader(title: 'Learning Stats'),
      const SizedBox(height: 14),
      Row(children: [
        StatCard(
            label: 'Enrolled',
            value: '${enrolled.length}',
            icon: Icons.school_outlined,
            color: AppTheme.primary),
        const SizedBox(width: 12),
        StatCard(
            label: 'Completed',
            value: '${completed.length}',
            icon: Icons.check_circle_outline,
            color: AppTheme.secondary),
        const SizedBox(width: 12),
        StatCard(
            label: 'Points',
            value: '${user.points}',
            icon: Icons.star_outline,
            color: AppTheme.accent),
      ]).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppTheme.cardDark
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(children: [
          CircularPercentIndicator(
              radius: 44,
              lineWidth: 10,
              percent: (user.completionPct / 100).clamp(0, 1),
              animation: true,
              animationDuration: 1000,
              progressColor: AppTheme.secondary,
              backgroundColor: AppTheme.secondary.withOpacity(0.1),
              circularStrokeCap: CircularStrokeCap.round,
              center: Text('${user.completionPct}%',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w800))),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('Overall Progress',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                    '${completed.length} of ${enrolled.length} courses completed',
                    style: const TextStyle(fontSize: 12, color: AppTheme.txt2)),
                if (user.quizHistory.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                      '${user.quizHistory.length} quiz${user.quizHistory.length > 1 ? 'zes' : ''} taken',
                      style:
                          const TextStyle(fontSize: 12, color: AppTheme.txt2)),
                ],
              ])),
        ]),
      ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.2),
    ]);
  }
}

class _CourseProgress extends StatelessWidget {
  final List<Course> enrolled;
  final AppUser user;
  const _CourseProgress({required this.enrolled, required this.user});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionHeader(
          title: 'My Courses',
          action: 'View all',
          onAction: () => context.go('/courses')),
      const SizedBox(height: 14),
      ...enrolled.asMap().entries.map((e) {
        final c = e.value;
        final pct = user.courseProgress[c.id] ?? 0;
        final color = Color(c.colorValue);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppTheme.cardDark
                : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(children: [
            Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.play_lesson_rounded, color: color, size: 24)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(c.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(
                        child: LinearPercentIndicator(
                            lineHeight: 5,
                            padding: EdgeInsets.zero,
                            percent: (pct / 100).clamp(0, 1),
                            progressColor: color,
                            backgroundColor: color.withOpacity(0.15),
                            barRadius: const Radius.circular(10))),
                    const SizedBox(width: 8),
                    Text('${pct.round()}%',
                        style: TextStyle(
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.w700)),
                  ]),
                ])),
            IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: AppTheme.txt2),
                onPressed: () => context.push('/course/${c.id}')),
          ]),
        )
            .animate(delay: Duration(milliseconds: 80 * e.key))
            .fadeIn()
            .slideX(begin: 0.1);
      }),
    ]);
  }
}

class _MenuSection extends StatelessWidget {
  final AuthProvider auth;
  final AppUser user;
  final CourseProvider cp;
  const _MenuSection(
      {required this.auth, required this.user, required this.cp});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeader(title: 'Account'),
      const SizedBox(height: 14),
      ...[
        (
          Icons.workspace_premium_outlined,
          'My Certificates',
          AppTheme.accent,
          () => context.go('/certificates')
        ),
        (
          Icons.bar_chart_rounded,
          'Progress Report',
          AppTheme.primary,
          () => _showProgressReport(context)
        ),
        (
          Icons.notifications_outlined,
          'Notifications',
          const Color(0xFF8B5CF6),
          () => _showNotifications(context)
        ),
        (
          Icons.help_outline_rounded,
          'Help & Support',
          AppTheme.secondary,
          () => _showHelpSupport(context)
        ),
      ].asMap().entries.map((e) {
        final item = e.value;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppTheme.cardDark
                : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.border),
          ),
          child: ListTile(
            leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: item.$3.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(item.$1, color: item.$3, size: 20)),
            title: Text(item.$2,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            trailing: const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppTheme.txt2),
            onTap: item.$4,
          ),
        )
            .animate(delay: Duration(milliseconds: 60 * e.key))
            .fadeIn()
            .slideX(begin: 0.1);
      }),
      const SizedBox(height: 10),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () async {
            final ok = await showDialog<bool>(
                context: context,
                useRootNavigator: true,
                builder: (_) => AlertDialog(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      title: const Text('Sign Out?'),
                      content: const Text('Are you sure you want to sign out?'),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(context, rootNavigator: true)
                                  .pop(false),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.of(context, rootNavigator: true)
                                  .pop(true),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.error,
                              foregroundColor: Colors.white),
                          child: const Text('Sign Out'),
                        ),
                      ],
                    ));
            if (ok == true) {
              await auth.logout();
              // if (context.mounted) {
              //   context.go('/login');
              // }
            }
          },
          icon: const Icon(Icons.logout_rounded, color: AppTheme.error),
          label:
              const Text('Sign Out', style: TextStyle(color: AppTheme.error)),
          style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppTheme.error)),
        ),
      ).animate(delay: 320.ms).fadeIn(),
    ]);
  }

  void _showProgressReport(BuildContext context) {
    final enrolled =
        cp.all.where((c) => user.enrolledCourses.contains(c.id)).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (_, ctrl) => Column(children: [
          Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2))),
          const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text('Progress Report',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
          Expanded(
              child: ListView(
                  controller: ctrl,
                  padding: const EdgeInsets.all(20),
                  children: [
                // Summary cards
                Row(children: [
                  _ReportCard(
                      'Total Lessons',
                      '${enrolled.fold(0, (s, c) => s + c.totalLessons)}',
                      Icons.play_lesson_outlined,
                      AppTheme.primary),
                  const SizedBox(width: 12),
                  _ReportCard(
                      'Completed',
                      '${user.lessonCompleted.values.where((v) => v).length}',
                      Icons.check_circle_outline,
                      AppTheme.secondary),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  _ReportCard('Quizzes Taken', '${user.quizHistory.length}',
                      Icons.quiz_outlined, AppTheme.accent),
                  const SizedBox(width: 12),
                  _ReportCard(
                      'Certificates',
                      '${user.completedCourses.length}',
                      Icons.workspace_premium_outlined,
                      const Color(0xFF8B5CF6)),
                ]),
                const SizedBox(height: 24),
                const Text('Course-wise Progress',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                if (enrolled.isEmpty)
                  const Center(
                      child: Text('No courses enrolled yet',
                          style: TextStyle(color: AppTheme.txt2)))
                else
                  ...enrolled.map((c) {
                    final pct = user.courseProgress[c.id] ?? 0;
                    final color = Color(c.colorValue);
                    final done =
                        c.lessons.where((l) => user.isLessonDone(l.id)).length;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppTheme.cardDark
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                      child: Text(c.title,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis)),
                                  Text('${pct.round()}%',
                                      style: TextStyle(
                                          color: color,
                                          fontWeight: FontWeight.w800)),
                                ]),
                            const SizedBox(height: 6),
                            LinearPercentIndicator(
                                lineHeight: 8,
                                padding: EdgeInsets.zero,
                                percent: (pct / 100).clamp(0, 1),
                                progressColor: color,
                                backgroundColor: color.withOpacity(0.15),
                                barRadius: const Radius.circular(10),
                                animation: true),
                            const SizedBox(height: 4),
                            Text('$done/${c.totalLessons} lessons • ${c.level}',
                                style: const TextStyle(
                                    fontSize: 11, color: AppTheme.txt2)),
                          ]),
                    );
                  }),
                if (user.quizHistory.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Text('Quiz History',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ...user.quizHistory.reversed.map((a) {
                    final course = cp.byId(a.courseId);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppTheme.cardDark
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(children: [
                        Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: (a.passed
                                      ? AppTheme.secondary
                                      : AppTheme.error)
                                  .withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                                a.passed
                                    ? Icons.check_rounded
                                    : Icons.close_rounded,
                                color: a.passed
                                    ? AppTheme.secondary
                                    : AppTheme.error,
                                size: 22)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(course?.title ?? 'Course Quiz',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              Text(
                                  '${a.score}/${a.total} correct • ${a.percentage.round()}%',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppTheme.txt2)),
                            ])),
                        Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (a.passed
                                      ? AppTheme.secondary
                                      : AppTheme.error)
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(a.passed ? 'Passed' : 'Failed',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: a.passed
                                        ? AppTheme.secondary
                                        : AppTheme.error))),
                      ]),
                    );
                  }),
                ],
              ])),
        ]),
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    final notifications = [
      (
        '🎉',
        'Welcome to Internee LMS!',
        'Start your first course today.',
        true
      ),
      (
        '📚',
        'New courses available',
        'Check out the latest courses added to our platform.',
        true
      ),
      (
        '🏆',
        'Keep it up!',
        'You\'re making great progress. Complete your enrolled courses to earn certificates.',
        false
      ),
      (
        '💡',
        'Tip: Use Mark Watched',
        'Click "Mark Watched" on each lesson to track your progress and earn points.',
        false
      ),
      (
        '🎯',
        'Quiz Reminder',
        'Take the course quiz after completing all lessons to earn your certificate.',
        false
      ),
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, ctrl) => Column(children: [
          Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              const Text('Notifications',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const Spacer(),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10)),
                  child: Text('${notifications.where((n) => n.$4).length} new',
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700))),
            ]),
          ),
          Expanded(
              child: ListView.separated(
            controller: ctrl,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: notifications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final n = notifications[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: n.$4
                      ? AppTheme.primary.withOpacity(0.04)
                      : (Theme.of(context).brightness == Brightness.dark
                          ? AppTheme.cardDark
                          : Colors.white),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: n.$4
                          ? AppTheme.primary.withOpacity(0.15)
                          : AppTheme.border),
                ),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.$1, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Row(children: [
                              Expanded(
                                  child: Text(n.$2,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13))),
                              if (n.$4)
                                Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                        color: AppTheme.primary,
                                        shape: BoxShape.circle)),
                            ]),
                            const SizedBox(height: 4),
                            Text(n.$3,
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.txt2,
                                    height: 1.4)),
                          ])),
                    ]),
              );
            },
          )),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  void _showHelpSupport(BuildContext context) {
    final faqs = [
      (
        'How do I track my progress?',
        'Click "Mark Watched" on each lesson after watching the video. Your progress is automatically saved and visible on your profile and course page.'
      ),
      (
        'How do I earn a certificate?',
        'Complete 100% of a course by marking all lessons as watched, then take the quiz. Your certificate will appear in the Certificates tab.'
      ),
      (
        'How does the quiz work?',
        'Each course has an 8-question quiz with a 5-minute timer. You need 60% or more to pass. You can retake it as many times as you want.'
      ),
      (
        'Why does the video open on YouTube?',
        'On web/Chrome, videos open in YouTube for the best playback experience. On the mobile app, they play directly in-app.'
      ),
      (
        'How do I earn points?',
        'Enroll in a course (+10 pts), complete each lesson (+5 pts), pass a quiz (+20 pts), and complete a full course (+50 pts).'
      ),
      (
        'Can I unenroll from a course?',
        'Currently, enrolled courses stay in your profile. You can browse and enroll in all 6 available courses.'
      ),
      (
        'Is this platform free?',
        'Yes! All 6 courses on Internee LMS are completely free. No hidden charges or subscriptions.'
      ),
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (_, ctrl) => Column(children: [
          Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2))),
          const Padding(
              padding: EdgeInsets.all(16),
              child: Row(children: [
                Icon(Icons.help_outline_rounded, color: AppTheme.secondary),
                SizedBox(width: 10),
                Text('Help & Support',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ])),
          Expanded(
              child: ListView(
                  controller: ctrl,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                  children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF059669)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Column(children: [
                    Icon(Icons.support_agent_rounded,
                        color: Colors.white, size: 36),
                    SizedBox(height: 8),
                    Text('Need help?',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    Text('Browse FAQs below or contact us',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ]),
                ),
                const SizedBox(height: 20),
                const Text('Frequently Asked Questions',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                ...faqs
                    .map((faq) => _FAQTile(question: faq.$1, answer: faq.$2)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppTheme.primary.withOpacity(0.15))),
                  child: Column(children: [
                    const Text('Still need help?',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 8),
                    const Text(
                        'Reach out to the Internee.pk team via the official website.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: AppTheme.txt2)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.language, size: 16),
                        label: const Text('Visit internee.pk'),
                      ),
                    ),
                  ]),
                ),
              ])),
        ]),
      ),
    );
  }
}

class _FAQTile extends StatefulWidget {
  final String question, answer;
  const _FAQTile({required this.question, required this.answer});
  @override
  State<_FAQTile> createState() => _FAQTileState();
}

class _FAQTileState extends State<_FAQTile> {
  bool _open = false;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.cardDark
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(children: [
        ListTile(
          title: Text(widget.question,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          trailing: Icon(
              _open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: AppTheme.txt2),
          onTap: () => setState(() => _open = !_open),
        ),
        if (_open)
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(widget.answer,
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.txt2, height: 1.5))),
      ]),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _ReportCard(this.label, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.15))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 8),
        Text(value,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: color.withOpacity(0.7),
                fontWeight: FontWeight.w600)),
      ]),
    ));
  }
}
