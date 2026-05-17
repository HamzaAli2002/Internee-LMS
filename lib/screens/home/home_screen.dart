import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/providers/course_provider.dart';
import 'package:internee_lms/utils/app_theme.dart';
import 'package:internee_lms/widgets/widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cp = context.watch<CourseProvider>();
    final user = auth.user!;
    final w = MediaQuery.sizeOf(context).width;
    final hPad = w >= 800 ? 48.0 : 16.0;
    final enrolled = cp.all.where((c) => user.enrolledCourses.contains(c.id)).toList();
    final featured = cp.all.take(4).toList();

    return Scaffold(
      body: CustomScrollView(slivers: [
        // ─── Hero header (no search bar overlap) ─────────────────────────
        SliverAppBar(
          expandedHeight: w >= 800 ? 200 : 170,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFF0EA5E9)])),
              padding: EdgeInsets.fromLTRB(hPad, kToolbarHeight + 16, hPad, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end, children: [
                Text('${_greeting()},', style: const TextStyle(color: Colors.white70, fontSize: 13))
                    .animate().fadeIn(duration: 500.ms),
                Text(user.fullName.split(' ').first,
                    style: TextStyle(color: Colors.white,
                        fontSize: w >= 800 ? 28 : 22, fontWeight: FontWeight.w800))
                    .animate().fadeIn(delay: 100.ms).slideX(begin: -0.2),
                const SizedBox(height: 4),
                Text('${cp.all.length} courses • ${user.points} points',
                    style: const TextStyle(color: Colors.white70, fontSize: 13))
                    .animate().fadeIn(delay: 150.ms),
              ]),
            ),
          ),
        ),

        SliverToBoxAdapter(child: Padding(
          padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 0),
          // Search bar — BELOW the app bar, NOT inside it
          child: GestureDetector(
            onTap: () => context.go('/courses'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppTheme.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
                boxShadow: Theme.of(context).brightness == Brightness.dark ? [] : [
                  BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0,2))
                ],
              ),
              child: const Row(children: [
                Icon(Icons.search_rounded, color: AppTheme.txt2, size: 20),
                SizedBox(width: 10),
                Text('Search courses, categories...', style: TextStyle(color: AppTheme.txt2, fontSize: 14)),
                Spacer(),
                Icon(Icons.tune_rounded, color: AppTheme.txt2, size: 18),
              ]),
            ).animate().fadeIn(delay: 50.ms).slideY(begin: 0.2),
          ),
        )),

        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 100),
          sliver: SliverList(delegate: SliverChildListDelegate([

            // ─── Stats ────────────────────────────────────────────────────
            Row(children: [
              StatCard(label: 'Enrolled', value: '${user.enrolledCourses.length}',
                  icon: Icons.school_outlined, color: AppTheme.primary),
              const SizedBox(width: 12),
              StatCard(label: 'Completed', value: '${user.completedCourses.length}',
                  icon: Icons.check_circle_outline, color: AppTheme.secondary),
              const SizedBox(width: 12),
              StatCard(label: 'Points', value: '${user.points}',
                  icon: Icons.star_outline, color: AppTheme.accent),
            ]).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
            const SizedBox(height: 28),

            // ─── Continue Learning ─────────────────────────────────────────
            if (enrolled.isNotEmpty) ...[
              SectionHeader(title: 'Continue Learning',
                  action: 'See all', onAction: () => context.go('/courses')),
              const SizedBox(height: 14),
              SizedBox(height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: enrolled.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final c = enrolled[i];
                    final pct = user.courseProgress[c.id] ?? 0;
                    final color = Color(c.colorValue);
                    return GestureDetector(
                      onTap: () => context.push('/course/${c.id}'),
                      child: Container(
                        width: 240,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppTheme.cardDark : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text(c.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              Text('${pct.round()}%', style: TextStyle(fontSize: 12,
                                  color: color, fontWeight: FontWeight.w700)),
                              Icon(Icons.play_arrow_rounded, color: color, size: 20),
                            ]),
                            const SizedBox(height: 4),
                            LinearPercentIndicator(lineHeight: 5, padding: EdgeInsets.zero,
                                percent: (pct / 100).clamp(0,1), progressColor: color,
                                backgroundColor: color.withOpacity(0.15), barRadius: const Radius.circular(10)),
                          ]),
                        ]),
                      ),
                    ).animate().fadeIn(delay: Duration(milliseconds: 120 + i * 60)).slideX(begin: 0.2);
                  },
                ),
              ),
              const SizedBox(height: 28),
            ],

            // ─── Featured Courses ──────────────────────────────────────────
            SectionHeader(title: 'All Courses',
                action: 'View all', onAction: () => context.go('/courses')),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: R.gridCols(context),
                  mainAxisSpacing: 14, crossAxisSpacing: 14,
                  childAspectRatio: R.cardRatio(context)),
              itemCount: featured.length,
              itemBuilder: (_, i) => CourseCard(
                course: featured[i],
                progress: user.courseProgress[featured[i].id],
                onTap: () => context.push('/course/${featured[i].id}'),
              ).animate().fadeIn(delay: Duration(milliseconds: 200 + i * 60)).slideY(begin: 0.15),
            ),
            const SizedBox(height: 28),

            // ─── Categories ───────────────────────────────────────────────
            const SectionHeader(title: 'Browse by Category'),
            const SizedBox(height: 14),
            Wrap(spacing: 10, runSpacing: 10,
              children: cp.categories.asMap().entries.map((e) {
                const colors = [AppTheme.primary, AppTheme.secondary, AppTheme.accent,
                    AppTheme.error, Color(0xFF8B5CF6), Color(0xFFEC4899)];
                final color = colors[e.key % colors.length];
                return GestureDetector(
                  onTap: () { cp.setFilter(cat: e.value); context.go('/courses'); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(color: color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: color.withOpacity(0.2))),
                    child: Text(e.value,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
                  ),
                );
              }).toList(),
            ).animate().fadeIn(delay: 300.ms),
          ])),
        ),
      ]),
    );
  }
}
