import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:internee_lms/providers/quiz_provider.dart';
import 'package:internee_lms/models/models.dart';
import 'package:internee_lms/utils/app_theme.dart';

class QuizResultScreen extends StatelessWidget {
  final QuizAttempt attempt;
  final String courseId;
  const QuizResultScreen({super.key, required this.attempt, required this.courseId});

  @override
  Widget build(BuildContext context) {
    final passed = attempt.passed;
    final pct = attempt.percentage;
    final w = MediaQuery.sizeOf(context).width;
    final hPad = w >= 600 ? 80.0 : 24.0;
    final color = passed ? AppTheme.secondary : AppTheme.error;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.read<QuizProvider>().reset();
          context.go('/course/$courseId');
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quiz Result'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () {
              context.read<QuizProvider>().reset();
              context.go('/course/$courseId');
            },
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 40),
          child: Column(children: [
            // Icon
            Container(width: 90, height: 90,
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(passed ? Icons.emoji_events_rounded : Icons.replay_rounded,
                  size: 48, color: color),
            ).animate()
                .scale(begin: const Offset(0.3,0.3), duration: 700.ms, curve: Curves.elasticOut)
                .fadeIn(duration: 400.ms),
            const SizedBox(height: 18),
            Text(passed ? '🎉 Congratulations!' : '💪 Keep Going!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800))
                .animate(delay: 200.ms).fadeIn().slideY(begin: 0.3),
            const SizedBox(height: 6),
            Text(passed ? 'You passed the quiz!' : 'You did not meet the passing score.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.txt2))
                .animate(delay: 300.ms).fadeIn(),
            const SizedBox(height: 32),

            // Score circle
            CircularPercentIndicator(
              radius: w >= 600 ? 110 : 90,
              lineWidth: 14,
              percent: (pct / 100).clamp(0, 1),
              animation: true, animationDuration: 1200,
              progressColor: color, backgroundColor: color.withOpacity(0.12),
              circularStrokeCap: CircularStrokeCap.round,
              center: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${pct.round()}%',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: color)),
                Text('${attempt.score}/${attempt.total}',
                    style: const TextStyle(fontSize: 13, color: AppTheme.txt2, fontWeight: FontWeight.w600)),
              ]),
            ).animate(delay: 400.ms).fadeIn(),
            const SizedBox(height: 32),

            // Stats row — responsive wrap
            Wrap(
              spacing: 12, runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _StatBubble('Score', '${attempt.score}', Icons.star_rounded, AppTheme.accent),
                _StatBubble('Total', '${attempt.total}', Icons.quiz_outlined, AppTheme.primary),
                _StatBubble('Time', _fmt(attempt.timeTakenSeconds), Icons.timer_outlined, AppTheme.txt2),
                _StatBubble('Status', passed ? 'Pass' : 'Fail',
                    passed ? Icons.check_circle : Icons.cancel, color),
              ],
            ).animate(delay: 600.ms).fadeIn().slideY(begin: 0.2),
            const SizedBox(height: 28),

            // Passing info banner
            Container(
              width: double.infinity, padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.06), borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Text(
                passed
                    ? '✅ You scored ${pct.round()}% — above the 60% passing score. Great work!'
                    : '❌ You scored ${pct.round()}%. The passing score is 60%. Review the lessons and try again!',
                style: TextStyle(fontSize: 14, color: color, fontWeight: FontWeight.w600, height: 1.5),
                textAlign: TextAlign.center,
              ),
            ).animate(delay: 700.ms).fadeIn(),
            const SizedBox(height: 28),

            // Answer review
            _AnswerReview(attempt: attempt).animate(delay: 800.ms).fadeIn(),
            const SizedBox(height: 28),

            // Buttons
            SizedBox(width: double.infinity, height: 52,
              child: ElevatedButton.icon(
                onPressed: () { context.read<QuizProvider>().reset(); context.go('/course/$courseId'); },
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back to Course'),
              ),
            ).animate(delay: 900.ms).fadeIn().slideY(begin: 0.2),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, height: 52,
              child: OutlinedButton.icon(
                onPressed: () { context.read<QuizProvider>().reset(); context.pushReplacement('/quiz/$courseId'); },
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: const Text('Retake Quiz'),
              ),
            ).animate(delay: 950.ms).fadeIn().slideY(begin: 0.2),
          ]),
        ),
      ),
    );
  }

  String _fmt(int s) {
    if (s < 60) return '${s}s';
    return '${s ~/ 60}m ${s % 60}s';
  }
}

class _StatBubble extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatBubble(this.label, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      child: Column(children: [
        Container(width: 52, height: 52,
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24)),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.txt2, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

class _AnswerReview extends StatefulWidget {
  final QuizAttempt attempt;
  const _AnswerReview({required this.attempt});
  @override State<_AnswerReview> createState() => _AnswerReviewState();
}

class _AnswerReviewState extends State<_AnswerReview> {
  bool _expanded = false;
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      GestureDetector(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? AppTheme.cardDark : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(children: [
            const Icon(Icons.fact_check_outlined, color: AppTheme.primary, size: 20),
            const SizedBox(width: 10),
            const Text('Review Your Answers', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const Spacer(),
            Icon(_expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: AppTheme.txt2),
          ]),
        ),
      ),
      if (_expanded) ...widget.attempt.answers.entries.toList().asMap().entries.map((e) {
        final qIdx = e.key;
        final entry = e.value;
        final userAns = entry.value;
        // We can't recover correct answer from attempt alone — just show what was answered
        return Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? AppTheme.cardDark : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 24, height: 24,
                decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
                child: Center(child: Text('${qIdx+1}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.primary)))),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Q${qIdx+1}: ${entry.key}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text('Your answer: $userAns',
                  style: const TextStyle(fontSize: 12, color: AppTheme.txt2)),
            ])),
          ]),
        );
      }),
    ]);
  }
}
