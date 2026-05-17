import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/providers/course_provider.dart';
import 'package:internee_lms/models/models.dart';
import 'package:internee_lms/utils/app_theme.dart';
import 'package:internee_lms/widgets/widgets.dart';

class CourseDetailScreen extends StatefulWidget {
  final String id;
  const CourseDetailScreen({super.key, required this.id});
  @override State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  bool _descExpanded = false;

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CourseProvider>();
    final auth = context.watch<AuthProvider>();
    final course = cp.byId(widget.id);
    if (course == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final user = auth.user!;
    final isEnrolled = user.enrolledCourses.contains(course.id);
    final progress = user.courseProgress[course.id] ?? 0.0;
    final color = Color(course.colorValue);
    final w = MediaQuery.sizeOf(context).width;
    final hPad = w >= 800 ? 48.0 : 16.0;
    final completedLessons = course.lessons.where((l) => user.isLessonDone(l.id)).length;

    Widget body = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 120),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ─── Thumbnail ──────────────────────────────────────────────────
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(aspectRatio: 16/9,
            child: Stack(fit: StackFit.expand, children: [
              CachedNetworkImage(imageUrl: course.thumbnail, fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: color.withOpacity(0.1)),
                  errorWidget: (_, __, ___) => Container(
                      decoration: BoxDecoration(gradient: LinearGradient(
                          colors: [color.withOpacity(0.8), color])),
                      child: Icon(Icons.play_circle_outline, color: Colors.white54, size: 64))),
              Container(color: Colors.black.withOpacity(0.25)),
              Center(child: GestureDetector(
                onTap: isEnrolled && course.lessons.isNotEmpty
                    ? () => context.push('/course/${course.id}/lesson/${course.lessons.first.id}')
                    : null,
                child: Container(width: 64, height: 64,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.92), shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20)]),
                  child: Icon(Icons.play_arrow_rounded, size: 36, color: color),
                ).animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(begin: const Offset(1,1), end: const Offset(1.07,1.07), duration: 1400.ms),
              )),
              Positioned(top: 14, left: 14, child: LevelBadge(course.level)),
            ]),
          ),
        ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
        const SizedBox(height: 20),

        // ─── Title ──────────────────────────────────────────────────────
        Text(course.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800))
            .animate().fadeIn(delay: 80.ms),
        const SizedBox(height: 10),

        // ─── Instructor ─────────────────────────────────────────────────
        Row(children: [
          CircleAvatar(radius: 18,
              backgroundImage: course.instructorAvatar.isNotEmpty
                  ? CachedNetworkImageProvider(course.instructorAvatar) : null,
              backgroundColor: color.withOpacity(0.2),
              child: course.instructorAvatar.isEmpty
                  ? Text(course.instructor[0], style: TextStyle(color: color, fontWeight: FontWeight.w700)) : null),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(course.instructor, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const Text('Instructor', style: TextStyle(fontSize: 11, color: AppTheme.txt2)),
          ]),
        ]).animate().fadeIn(delay: 120.ms),
        const SizedBox(height: 14),

        // ─── Stats row ──────────────────────────────────────────────────
        Wrap(spacing: 8, runSpacing: 8, children: [
          _Badge(Icons.star_rounded, course.rating.toStringAsFixed(1), Colors.amber),
          _Badge(Icons.people_outline, '${_fmt(course.students)} students', AppTheme.primary),
          _Badge(Icons.access_time_rounded, course.duration, AppTheme.secondary),
          _Badge(Icons.play_lesson_outlined, '${course.totalLessons} lessons', AppTheme.accent),
        ]).animate().fadeIn(delay: 150.ms),
        const SizedBox(height: 14),

        // ─── Tags ───────────────────────────────────────────────────────
        Wrap(spacing: 6, runSpacing: 6,
          children: course.tags.map((t) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
            child: Text(t, style: const TextStyle(fontSize: 12, color: AppTheme.txt2, fontWeight: FontWeight.w500)),
          )).toList(),
        ).animate().fadeIn(delay: 170.ms),
        const SizedBox(height: 20),

        // ─── Progress (if enrolled) ──────────────────────────────────────
        if (isEnrolled) ...[
          Container(padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: color.withOpacity(0.06),
                borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.15))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Your Progress', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                Text('${progress.round()}%',
                    style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16)),
              ]),
              const SizedBox(height: 8),
              LinearPercentIndicator(lineHeight: 10, padding: EdgeInsets.zero,
                  percent: (progress / 100).clamp(0,1), progressColor: color,
                  backgroundColor: color.withOpacity(0.15), barRadius: const Radius.circular(10),
                  animation: true, animationDuration: 800),
              const SizedBox(height: 6),
              Text('$completedLessons of ${course.lessons.length} lessons completed',
                  style: const TextStyle(fontSize: 12, color: AppTheme.txt2)),
            ]),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 20),
        ],

        // ─── Description ────────────────────────────────────────────────
        const Text('About this Course',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        AnimatedCrossFade(
          crossFadeState: _descExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
          firstChild: Text(course.description, maxLines: 3, overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.txt2, height: 1.6)),
          secondChild: Text(course.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.txt2, height: 1.6)),
        ),
        GestureDetector(
          onTap: () => setState(() => _descExpanded = !_descExpanded),
          child: Text(_descExpanded ? 'Show less' : 'Read more',
              style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700, fontSize: 13)),
        ),
        const SizedBox(height: 24),

        // ─── Course Content ──────────────────────────────────────────────
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Course Content (${course.lessons.length} lessons)',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          if (isEnrolled) GestureDetector(
            onTap: () => context.push('/quiz/${course.id}'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.accent.withOpacity(0.3))),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.quiz_outlined, size: 15, color: AppTheme.accent),
                SizedBox(width: 5),
                Text('Take Quiz', style: TextStyle(fontSize: 12,
                    color: AppTheme.accent, fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        ...course.lessons.asMap().entries.map((e) {
          final i = e.key; final lesson = e.value;
          final canAccess = isEnrolled || lesson.isPreview;
          final isDone = user.isLessonDone(lesson.id);
          return GestureDetector(
            onTap: canAccess
                ? () => context.push('/course/${course.id}/lesson/${lesson.id}')
                : null,
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark ? AppTheme.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDone ? AppTheme.secondary.withOpacity(0.3) : AppTheme.border),
              ),
              child: Row(children: [
                Container(width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: isDone ? AppTheme.secondary.withOpacity(0.1)
                        : canAccess ? color.withOpacity(0.1) : Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: isDone
                      ? const Icon(Icons.check_rounded, color: AppTheme.secondary, size: 18)
                      : canAccess
                          ? Text('${i+1}', style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 14))
                          : const Icon(Icons.lock_outline, size: 16, color: AppTheme.txt2)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(lesson.title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                      color: canAccess ? null : AppTheme.txt2),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(lesson.duration,
                      style: const TextStyle(fontSize: 11, color: AppTheme.txt2)),
                ])),
                if (lesson.isPreview && !isEnrolled)
                  Container(margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppTheme.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6)),
                    child: const Text('Free', style: TextStyle(fontSize: 10,
                        color: AppTheme.secondary, fontWeight: FontWeight.w700))),
                if (canAccess && !isDone)
                  Padding(padding: const EdgeInsets.only(left: 6),
                      child: Icon(Icons.play_circle_outline, size: 20, color: color)),
              ]),
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: 30 * i)).slideX(begin: 0.05);
        }),
      ]),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(course.title, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => context.pop()),
      ),
      body: w >= 900
          ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 2, child: body),
              const VerticalDivider(width: 1),
              SizedBox(width: 320, child: _SidePanel(course: course, isEnrolled: isEnrolled,
                  auth: auth, color: color)),
            ])
          : body,
      bottomNavigationBar: w >= 900 ? null : _BottomCTA(
          course: course, isEnrolled: isEnrolled, auth: auth, color: color),
    );
  }

  String _fmt(int n) => n >= 1000 ? '${(n/1000).toStringAsFixed(1)}k' : '$n';
}

class _Badge extends StatelessWidget {
  final IconData icon; final String label; final Color color;
  const _Badge(this.icon, this.label, this.color);
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 14, color: color), const SizedBox(width: 3),
    Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
  ]);
}

class _SidePanel extends StatelessWidget {
  final Course course; final bool isEnrolled;
  final AuthProvider auth; final Color color;
  const _SidePanel({required this.course, required this.isEnrolled, required this.auth, required this.color});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(children: [
      if (!isEnrolled) ...[
        const Text('Start Learning Today', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        const SizedBox(height: 6),
        const Text('100% free • Lifetime access', textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.txt2, fontSize: 13)),
        const SizedBox(height: 20),
      ],
      _CTAButton(course: course, isEnrolled: isEnrolled, auth: auth, color: color),
      const SizedBox(height: 20),
      _Includes(course: course),
    ]));
  }
}

class _BottomCTA extends StatelessWidget {
  final Course course; final bool isEnrolled;
  final AuthProvider auth; final Color color;
  const _BottomCTA({required this.course, required this.isEnrolled, required this.auth, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16,12,16,28),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0,-4))],
      ),
      child: _CTAButton(course: course, isEnrolled: isEnrolled, auth: auth, color: color),
    );
  }
}

class _CTAButton extends StatelessWidget {
  final Course course; final bool isEnrolled;
  final AuthProvider auth; final Color color;
  const _CTAButton({required this.course, required this.isEnrolled, required this.auth, required this.color});
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: double.infinity, height: 52,
      child: ElevatedButton.icon(
        onPressed: () async {
          if (isEnrolled) {
            if (course.lessons.isNotEmpty) {
              context.push('/course/${course.id}/lesson/${course.lessons.first.id}');
            }
          } else {
            await auth.enroll(course.id);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: const Text('Enrolled! Start learning now 🎉'),
                backgroundColor: AppTheme.secondary, behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ));
            }
          }
        },
        // Fix: white text on both colors for proper contrast
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnrolled ? AppTheme.secondary : color,
          foregroundColor: Colors.white,
        ),
        icon: Icon(isEnrolled ? Icons.play_arrow_rounded : Icons.school_outlined, size: 20),
        label: Text(isEnrolled ? 'Continue Learning' : 'Enroll for Free',
            style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _Includes extends StatelessWidget {
  final Course course;
  const _Includes({required this.course});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppTheme.cardDark : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('This course includes', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 12),
        ...[
          (Icons.ondemand_video_outlined, '${course.totalLessons} video lessons'),
          (Icons.quiz_outlined, 'Quiz with scoring & certificate'),
          (Icons.workspace_premium_outlined, 'Certificate on completion'),
          (Icons.all_inclusive, 'Lifetime access'),
          (Icons.phone_android_outlined, 'Mobile & desktop'),
        ].map((e) => Padding(padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Icon(e.$1, size: 18, color: AppTheme.primary),
              const SizedBox(width: 10),
              Text(e.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            ]))),
      ]),
    );
  }
}
