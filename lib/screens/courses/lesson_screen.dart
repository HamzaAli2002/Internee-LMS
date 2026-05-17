import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/providers/course_provider.dart';
import 'package:internee_lms/models/models.dart';
import 'package:internee_lms/utils/app_theme.dart';

class LessonScreen extends StatefulWidget {
  final String courseId, lessonId;
  const LessonScreen(
      {super.key, required this.courseId, required this.lessonId});
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  YoutubePlayerController? _ytCtrl;
  int _currentIdx = 0;
  late List<Lesson> _lessons;
  late Course _course;

  @override
  void initState() {
    super.initState();
    final cp = context.read<CourseProvider>();
    _course = cp.byId(widget.courseId)!;
    _lessons = _course.lessons;
    _currentIdx = _lessons.indexWhere((l) => l.id == widget.lessonId);
    if (_currentIdx < 0) _currentIdx = 0;
    if (!kIsWeb) _initPlayer(_lessons[_currentIdx].youtubeId);
  }

  void _initPlayer(String videoId) {
    // Properly dispose old controller before creating new one
    _ytCtrl?.dispose();
    _ytCtrl = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        disableDragSeek: false,
        loop: false,
        forceHD: false,
        enableCaption: false,
      ),
    );
    // Force UI rebuild with new controller
    if (mounted) setState(() {});
  }

  void _goTo(int idx) {
    if (idx < 0 || idx >= _lessons.length) return;
    // Pause current video before switching
    _ytCtrl?.pause();
    setState(() => _currentIdx = idx);
    if (!kIsWeb) _initPlayer(_lessons[idx].youtubeId);
  }

  void _markWatched() {
    final auth = context.read<AuthProvider>();
    final lesson = _lessons[_currentIdx];
    final allIds = _lessons.map((l) => l.id).toList();
    auth.completeLesson(widget.courseId, lesson.id, allIds);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Row(children: [
        Icon(Icons.check_circle, color: Colors.white, size: 18),
        SizedBox(width: 8),
        Text('Lesson marked as watched! +5 points 🎉'),
      ]),
      backgroundColor: AppTheme.secondary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  void dispose() {
    _ytCtrl?.dispose();
    _ytCtrl = null;
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  AppBar _buildAppBar(Lesson lesson, bool isDone) {
    return AppBar(
      backgroundColor: Colors.black,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Text(
        lesson.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14, color: Colors.white),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () {
          _ytCtrl?.pause();
          context.pop();
        },
      ),
      actions: [
        if (isDone)
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Icon(Icons.check_circle_rounded,
                color: AppTheme.secondary, size: 22),
          ).animate().scale(
              begin: const Offset(0, 0),
              curve: Curves.elasticOut,
              duration: 500.ms)
        else
          TextButton.icon(
            onPressed: _markWatched,
            icon: const Icon(Icons.check_circle_outline,
                color: Colors.white70, size: 16),
            label: const Text('Mark Watched',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lesson = _lessons[_currentIdx];
    final isDone = auth.user?.isLessonDone(lesson.id) ?? false;
    final w = MediaQuery.sizeOf(context).width;

    // ── WEB: simple scaffold, no YoutubePlayerBuilder needed ──────────────
    if (kIsWeb) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: _buildAppBar(lesson, isDone),
        body: w >= 900
            ? _WideLayout(
                videoWidget: _WebVideoCard(lesson: lesson),
                lesson: lesson,
                lessons: _lessons,
                currentIdx: _currentIdx,
                courseId: widget.courseId,
                auth: auth,
                onSelect: _goTo,
              )
            : _NarrowLayout(
                videoWidget: _WebVideoCard(lesson: lesson),
                lesson: lesson,
                lessons: _lessons,
                currentIdx: _currentIdx,
                courseId: widget.courseId,
                auth: auth,
                onPrev:
                    _currentIdx > 0 ? () => _goTo(_currentIdx - 1) : null,
                onNext: _currentIdx < _lessons.length - 1
                    ? () => _goTo(_currentIdx + 1)
                    : null,
                onSelect: _goTo,
                onMarkWatched: isDone ? null : _markWatched,
              ),
      );
    }

    // ── MOBILE: YoutubePlayerBuilder handles fullscreen ───────────────────
    if (_ytCtrl == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
            child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return YoutubePlayerBuilder(
      onExitFullScreen: () {
        SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
            overlays: SystemUiOverlay.values);
      },
      player: YoutubePlayer(
        controller: _ytCtrl!,
        showVideoProgressIndicator: true,
        progressIndicatorColor: AppTheme.primary,
        progressColors: const ProgressBarColors(
          playedColor: AppTheme.primary,
          handleColor: AppTheme.primary,
          bufferedColor: Colors.white38,
          backgroundColor: Colors.black26,
        ),
        // Fix: prevent touch events from being swallowed and causing freeze
        bottomActions: [
          CurrentPosition(),
          ProgressBar(isExpanded: true),
          RemainingDuration(),
          const PlaybackSpeedButton(),
          FullScreenButton(),
        ],
      ),
      builder: (ctx, player) => Scaffold(
        backgroundColor: Colors.black,
        appBar: _buildAppBar(lesson, isDone),
        body: w >= 900
            ? _WideLayout(
                videoWidget: player,
                lesson: lesson,
                lessons: _lessons,
                currentIdx: _currentIdx,
                courseId: widget.courseId,
                auth: auth,
                onSelect: _goTo,
              )
            : _NarrowLayout(
                videoWidget: player,
                lesson: lesson,
                lessons: _lessons,
                currentIdx: _currentIdx,
                courseId: widget.courseId,
                auth: auth,
                onPrev: _currentIdx > 0
                    ? () => _goTo(_currentIdx - 1)
                    : null,
                onNext: _currentIdx < _lessons.length - 1
                    ? () => _goTo(_currentIdx + 1)
                    : null,
                onSelect: _goTo,
                onMarkWatched: isDone ? null : _markWatched,
              ),
      ),
    );
  }
}

// ─── Web: thumbnail + open YouTube ───────────────────────────────────────────
class _WebVideoCard extends StatelessWidget {
  final Lesson lesson;
  const _WebVideoCard({required this.lesson});

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      Image.network(
        lesson.thumbnail,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Container(color: const Color(0xFF1a1a2e)),
      ),
      Container(color: Colors.black.withOpacity(0.5)),
      Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          GestureDetector(
            onTap: () async {
              final url = Uri.parse(
                  'https://www.youtube.com/watch?v=${lesson.youtubeId}');
              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              }
            },
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFFF0000),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Colors.red.withOpacity(0.4),
                      blurRadius: 24,
                      spreadRadius: 4)
                ],
              ),
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 48),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                begin: const Offset(1, 1),
                end: const Offset(1.08, 1.08),
                duration: 1200.ms),
          ),
          const SizedBox(height: 16),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white30),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.open_in_new_rounded,
                  color: Colors.white, size: 16),
              SizedBox(width: 8),
              Text('Watch on YouTube',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14)),
            ]),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              lesson.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 13, height: 1.4),
            ),
          ),
        ]),
      ),
    ]);
  }
}

// ─── Narrow Layout ────────────────────────────────────────────────────────────
class _NarrowLayout extends StatelessWidget {
  final Widget videoWidget;
  final Lesson lesson;
  final List<Lesson> lessons;
  final int currentIdx;
  final String courseId;
  final AuthProvider auth;
  final VoidCallback? onPrev, onNext, onMarkWatched;
  final void Function(int) onSelect;

  const _NarrowLayout({
    required this.videoWidget,
    required this.lesson,
    required this.lessons,
    required this.currentIdx,
    required this.courseId,
    required this.auth,
    required this.onPrev,
    required this.onNext,
    required this.onSelect,
    required this.onMarkWatched,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      AspectRatio(aspectRatio: 16 / 9, child: videoWidget),
      Expanded(
        child: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(children: [
                Expanded(
                  child: Text(lesson.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                if (onMarkWatched != null)
                  ElevatedButton.icon(
                    onPressed: onMarkWatched,
                    icon: const Icon(Icons.check_rounded, size: 14),
                    label:
                        const Text('Done', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  )
                else
                  const Row(children: [
                    Icon(Icons.check_circle_rounded,
                        color: AppTheme.secondary, size: 18),
                    SizedBox(width: 4),
                    Text('Watched',
                        style: TextStyle(
                            color: AppTheme.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700)),
                  ]),
              ]),
              const SizedBox(height: 4),
              Text(
                'Lesson ${currentIdx + 1} of ${lessons.length}  •  ${lesson.duration}',
                style:
                    const TextStyle(fontSize: 12, color: AppTheme.txt2),
              ),
              const SizedBox(height: 14),
              // Prev / Next — same style
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onPrev,
                    icon: const Icon(Icons.skip_previous_rounded,
                        size: 18),
                    label: const Text('Previous'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.skip_next_rounded, size: 18),
                    label: const Text('Next'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 18),
              Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                Text('All Lessons (${lessons.length})',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                TextButton.icon(
                  onPressed: () => context.push('/quiz/$courseId'),
                  icon: const Icon(Icons.quiz_outlined,
                      size: 16, color: AppTheme.accent),
                  label: const Text('Take Quiz',
                      style: TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 8),
              ...lessons.asMap().entries.map((e) => _LessonTile(
                    lesson: e.value,
                    index: e.key,
                    isActive: e.key == currentIdx,
                    isDone: auth.user?.isLessonDone(e.value.id) ?? false,
                    onTap: () => onSelect(e.key),
                  )),
              const SizedBox(height: 30),
            ]),
          ),
        ),
      ),
    ]);
  }
}

// ─── Wide Layout ──────────────────────────────────────────────────────────────
class _WideLayout extends StatelessWidget {
  final Widget videoWidget;
  final Lesson lesson;
  final List<Lesson> lessons;
  final int currentIdx;
  final String courseId;
  final AuthProvider auth;
  final void Function(int) onSelect;

  const _WideLayout({
    required this.videoWidget,
    required this.lesson,
    required this.lessons,
    required this.currentIdx,
    required this.courseId,
    required this.auth,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        flex: 3,
        child: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                    aspectRatio: 16 / 9, child: videoWidget),
              ),
              const SizedBox(height: 16),
              Text(lesson.title,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                  'Lesson ${currentIdx + 1} of ${lessons.length}  •  ${lesson.duration}',
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.txt2)),
            ]),
          ),
        ),
      ),
      const VerticalDivider(width: 1),
      SizedBox(
        width: 300,
        child: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                  border: Border(
                      bottom: BorderSide(color: AppTheme.border))),
              child: Row(children: [
                const Text('Lessons',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const Spacer(),
                Text('${lessons.length}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.txt2)),
              ]),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: lessons.length + 1,
                itemBuilder: (_, i) {
                  if (i == lessons.length) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            context.push('/quiz/$courseId'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accent,
                            foregroundColor: Colors.white),
                        icon: const Icon(Icons.quiz_outlined, size: 18),
                        label: const Text('Take Quiz'),
                      ),
                    );
                  }
                  return _LessonTile(
                    lesson: lessons[i],
                    index: i,
                    isActive: i == currentIdx,
                    isDone: auth.user?.isLessonDone(lessons[i].id) ??
                        false,
                    onTap: () => onSelect(i),
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    ]);
  }
}

// ─── Lesson Tile ──────────────────────────────────────────────────────────────
class _LessonTile extends StatelessWidget {
  final Lesson lesson;
  final int index;
  final bool isActive, isDone;
  final VoidCallback onTap;

  const _LessonTile({
    required this.lesson,
    required this.index,
    required this.isActive,
    required this.isDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 4),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.primary.withOpacity(0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isActive
                  ? AppTheme.primary.withOpacity(0.3)
                  : Colors.transparent),
        ),
        child: Row(children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isDone
                  ? AppTheme.secondary
                  : isActive
                      ? AppTheme.primary
                      : const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isDone
                  ? const Icon(Icons.check_rounded,
                      color: Colors.white, size: 14)
                  : Text('${index + 1}',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isActive
                              ? Colors.white
                              : AppTheme.txt2)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(
                lesson.title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppTheme.primary : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (lesson.duration.isNotEmpty)
                Text(lesson.duration,
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.txt2)),
            ]),
          ),
          if (isActive && !isDone)
            const Icon(Icons.play_arrow_rounded,
                color: AppTheme.primary, size: 18),
        ]),
      ),
    );
  }
}
