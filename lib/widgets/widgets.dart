import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:internee_lms/models/models.dart';
import 'package:internee_lms/utils/app_theme.dart';

// ─── Course Card ──────────────────────────────────────────────────────────────
class CourseCard extends StatelessWidget {
  final Course course;
  final double? progress;
  final VoidCallback? onTap;
  const CourseCard({super.key, required this.course, this.progress, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = Color(course.colorValue);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: isDark ? const Color(0xFF334155) : AppTheme.border),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3))
                ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Thumbnail
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(18)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: course.thumbnail.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: course.thumbnail,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          _ThumbPlaceholder(color: color),
                      errorWidget: (_, __, ___) =>
                          _ThumbPlaceholder(color: color))
                  : _ThumbPlaceholder(color: color),
            ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                // Category badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6)),
                  child: Text(course.category,
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: color),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(height: 6),
                // Title
                Expanded(
                  child: Text(course.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700, height: 1.3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(height: 4),
                // Instructor
                Text(course.instructor,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppTheme.txt2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                // Rating + lessons row
                Row(children: [
                  const Icon(Icons.star_rounded,
                      color: Colors.amber, size: 14),
                  const SizedBox(width: 2),
                  Text(course.rating.toStringAsFixed(1),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  const Icon(Icons.play_lesson_outlined,
                      size: 13, color: AppTheme.txt2),
                  const SizedBox(width: 3),
                  Text('${course.totalLessons}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppTheme.txt2)),
                ]),
                // Progress bar (if enrolled)
                if (progress != null && progress! > 0) ...[
                  const SizedBox(height: 8),
                  LinearPercentIndicator(
                    lineHeight: 5,
                    padding: EdgeInsets.zero,
                    percent: (progress! / 100).clamp(0, 1),
                    progressColor: color,
                    backgroundColor: color.withOpacity(0.15),
                    barRadius: const Radius.circular(10),
                  ),
                  const SizedBox(height: 2),
                  Text('${progress!.round()}% complete',
                      style: TextStyle(
                          fontSize: 10,
                          color: color,
                          fontWeight: FontWeight.w600)),
                ],
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _ThumbPlaceholder extends StatelessWidget {
  final Color color;
  const _ThumbPlaceholder({required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: color.withOpacity(0.1),
      child: Center(
          child: Icon(Icons.play_circle_outline,
              color: color.withOpacity(0.5), size: 42)),
    );
  }
}

// ─── Shimmer grid ─────────────────────────────────────────────────────────────
class ShimmerGrid extends StatelessWidget {
  final int cols;
  const ShimmerGrid({super.key, this.cols = 2});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72),
      itemCount: 6,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: isDark
            ? const Color(0xFF1E293B)
            : const Color(0xFFE2E8F0),
        highlightColor: isDark
            ? const Color(0xFF334155)
            : const Color(0xFFF8FAFC),
        child: Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18))),
      ),
    );
  }
}

// ─── Stat card ────────────────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const StatCard(
      {super.key,
      required this.label,
      required this.value,
      required this.icon,
      required this.color});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: color)),
          ),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  color: color.withOpacity(0.7),
                  fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

// ─── Level badge ─────────────────────────────────────────────────────────────
class LevelBadge extends StatelessWidget {
  final String level;
  const LevelBadge(this.level, {super.key});
  Color get _color {
    switch (level.toLowerCase()) {
      case 'beginner':
        return AppTheme.secondary;
      case 'intermediate':
        return AppTheme.accent;
      case 'advanced':
        return AppTheme.error;
      default:
        return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: _color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: _color.withOpacity(0.4))),
      child: Text(level,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _color)),
    );
  }
}

// ─── Section header ───────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionHeader(
      {super.key, required this.title, this.action, this.onAction});
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Expanded(
        child: Text(title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
      ),
      if (action != null)
        GestureDetector(
          onTap: onAction,
          child: Text(action!,
              style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13)),
        ),
    ]);
  }
}

// ─── Empty state ─────────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final String? buttonLabel;
  final VoidCallback? onButton;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle,
      this.buttonLabel,
      this.onButton});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 72, color: Colors.grey.shade300).animate(
              onPlay: (c) => c.repeat(reverse: true)).scale(
              begin: const Offset(0.95, 0.95),
              end: const Offset(1.05, 1.05),
              duration: 1800.ms),
          const SizedBox(height: 20),
          Text(title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700, color: AppTheme.txt2),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(subtitle,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.txt2),
              textAlign: TextAlign.center),
          if (buttonLabel != null) ...[
            const SizedBox(height: 24),
            ElevatedButton(
                onPressed: onButton, child: Text(buttonLabel!)),
          ],
        ]),
      ),
    );
  }
}

// ─── Responsive helpers ───────────────────────────────────────────────────────
class R {
  static double w(BuildContext ctx) => MediaQuery.sizeOf(ctx).width;
  static double h(BuildContext ctx) => MediaQuery.sizeOf(ctx).height;

  static bool isMobile(BuildContext ctx) => w(ctx) < 600;
  static bool isTablet(BuildContext ctx) =>
      w(ctx) >= 600 && w(ctx) < 1024;
  static bool isDesktop(BuildContext ctx) => w(ctx) >= 1024;

  static EdgeInsets hPad(BuildContext ctx) {
    if (isDesktop(ctx))
      return const EdgeInsets.symmetric(horizontal: 80);
    if (isTablet(ctx))
      return const EdgeInsets.symmetric(horizontal: 40);
    return const EdgeInsets.symmetric(horizontal: 16);
  }

  static int gridCols(BuildContext ctx) {
    if (isDesktop(ctx)) return 3;
    if (isTablet(ctx)) return 3;
    return 2;
  }

  static double cardRatio(BuildContext ctx) =>
      isTablet(ctx) || isDesktop(ctx) ? 0.78 : 0.72;
}
