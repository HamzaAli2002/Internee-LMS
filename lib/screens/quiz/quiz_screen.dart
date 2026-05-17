import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:internee_lms/providers/quiz_provider.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/models/models.dart';
import 'package:internee_lms/utils/app_theme.dart';

class QuizScreen extends StatefulWidget {
  final String courseId;
  const QuizScreen({super.key, required this.courseId});
  @override State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _page = PageController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().load(widget.courseId);
    });
  }

  @override
  void dispose() { _page.dispose(); super.dispose(); }

  void _animateTo(int i) => _page.animateToPage(i,
      duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);

  Future<bool> _onWillPop() async {
    if (context.read<QuizProvider>().submitted) {
      context.read<QuizProvider>().reset();
      return true;
    }
    final go = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Exit Quiz?'),
      content: const Text('Your quiz progress will be lost if you go back.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Stay')),
        ElevatedButton(onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Exit')),
      ],
    ));
    if (go == true) context.read<QuizProvider>().reset();
    return go == true;
  }

  Future<void> _submit() async {
    final qp = context.read<QuizProvider>();
    final unanswered = qp.total - qp.answeredCount;
    if (unanswered > 0) {
      final go = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Submit Quiz?'),
        content: Text('You have $unanswered unanswered question${unanswered > 1 ? 's' : ''}. Submit anyway?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Review')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Submit')),
        ],
      ));
      if (go != true) return;
    }
    final attempt = await qp.submit(widget.courseId);
    await context.read<AuthProvider>().saveQuizAttempt(attempt);
    if (mounted) {
      context.pushReplacement('/quiz-result',
          extra: {'attempt': attempt, 'courseId': widget.courseId});
    }
  }

  @override
  Widget build(BuildContext context) {
    final qp = context.watch<QuizProvider>();
    final w = MediaQuery.sizeOf(context).width;
    final pad = w >= 800 ? 80.0 : 16.0;

    if (qp.loading) return Scaffold(
      appBar: AppBar(title: const Text('Loading Quiz...')),
      body: const Center(child: CircularProgressIndicator()),
    );

    final quiz = qp.quiz;
    if (quiz == null) return const Scaffold(body: Center(child: Text('Quiz not found')));

    if (qp.timeUp && !qp.submitted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _submit());
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) { final ok = await _onWillPop(); if (ok && context.mounted) context.pop(); }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(quiz.title),
          leading: IconButton(icon: const Icon(Icons.close),
              onPressed: () async { final ok = await _onWillPop(); if (ok && context.mounted) context.pop(); }),
          actions: [
            // Timer
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: qp.remaining < 60 ? AppTheme.error.withOpacity(0.1) : AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.timer_outlined, size: 15,
                    color: qp.remaining < 60 ? AppTheme.error : AppTheme.primary),
                const SizedBox(width: 4),
                Text(qp.timerStr, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14,
                    color: qp.remaining < 60 ? AppTheme.error : AppTheme.primary)),
              ]),
            ),
          ],
        ),
        body: Column(children: [
          // Progress bar
          Padding(
            padding: EdgeInsets.fromLTRB(pad, 12, pad, 0),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Question ${qp.idx + 1} of ${qp.total}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                Text('${qp.answeredCount}/${qp.total} answered',
                    style: const TextStyle(fontSize: 12, color: AppTheme.txt2)),
              ]),
              const SizedBox(height: 8),
              ClipRRect(borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: qp.total > 0 ? (qp.idx + 1) / qp.total : 0, minHeight: 6,
                  backgroundColor: const Color(0xFFE2E8F0), color: AppTheme.primary,
                ),
              ),
            ]),
          ),

          // Questions pager
          Expanded(child: PageView.builder(
            controller: _page,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: quiz.questions.length,
            itemBuilder: (_, i) => Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: _QuestionPage(question: quiz.questions[i], qp: qp),
            ).animate(key: ValueKey(i)).fadeIn(duration: 250.ms).slideX(begin: 0.05),
          )),

          // Navigation
          Container(
            padding: EdgeInsets.fromLTRB(pad, 10, pad, MediaQuery.paddingOf(context).bottom + 16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0,-4))],
            ),
            child: Column(children: [
              // Dot navigator — scrollable
              SizedBox(height: 36, child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: quiz.questions.length,
                itemBuilder: (_, i) {
                  final answered = qp.isAnswered(quiz.questions[i].id);
                  final active = qp.idx == i;
                  return GestureDetector(
                    onTap: () { qp.jump(i); _animateTo(i); },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 6),
                      width: active ? 36 : 30, height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active ? AppTheme.primary : answered ? AppTheme.secondary : const Color(0xFFE2E8F0),
                      ),
                      child: Center(child: Text('${i + 1}', style: TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w800,
                          color: active || answered ? Colors.white : AppTheme.txt2))),
                    ),
                  );
                },
              )),
              const SizedBox(height: 10),
              Row(children: [
                if (qp.idx > 0) ...[
                  Expanded(child: OutlinedButton.icon(
                    onPressed: () { qp.prev(); _animateTo(qp.idx); },
                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 14),
                    label: const Text('Prev'),
                  )),
                  const SizedBox(width: 12),
                ],
                Expanded(flex: 2, child: qp.isLast
                    ? ElevatedButton.icon(
                        onPressed: qp.submitting ? null : _submit,
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondary),
                        icon: qp.submitting
                            ? const SizedBox(width: 18, height: 18,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.check_rounded, size: 18),
                        label: Text(qp.submitting ? 'Submitting...' : 'Submit Quiz'),
                      )
                    : ElevatedButton.icon(
                        onPressed: () { qp.next(); _animateTo(qp.idx); },
                        icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                        label: const Text('Next'),
                      ),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _QuestionPage extends StatelessWidget {
  final QuizQuestion question;
  final QuizProvider qp;
  const _QuestionPage({required this.question, required this.qp});

  @override
  Widget build(BuildContext context) {
    final selected = qp.answerFor(question.id);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primary.withOpacity(0.15)),
          ),
          child: Text(question.question,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.5)),
        ),
        const SizedBox(height: 20),
        ...question.options.asMap().entries.map((e) {
          const labels = ['A', 'B', 'C', 'D'];
          final isSelected = selected == e.value;
          return GestureDetector(
            onTap: () => qp.answer(question.id, e.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary.withOpacity(0.06)
                    : (Theme.of(context).brightness == Brightness.dark ? AppTheme.cardDark : Colors.white),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isSelected ? AppTheme.primary : AppTheme.border, width: isSelected ? 2 : 1),
              ),
              child: Row(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 34, height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? AppTheme.primary : const Color(0xFFF1F5F9),
                    border: Border.all(color: isSelected ? AppTheme.primary : AppTheme.border),
                  ),
                  child: Center(child: Text(e.key < labels.length ? labels[e.key] : '${e.key+1}',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13,
                          color: isSelected ? Colors.white : AppTheme.txt2))),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(e.value, style: TextStyle(fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppTheme.primary : null))),
                if (isSelected)
                  const Icon(Icons.check_circle_rounded, color: AppTheme.primary, size: 22)
                      .animate().scale(begin: const Offset(0,0), duration: 250.ms, curve: Curves.elasticOut),
              ]),
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: 40 * e.key)).slideX(begin: 0.05);
        }),
      ]),
    );
  }
}
