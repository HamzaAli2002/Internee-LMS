import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:internee_lms/models/models.dart';
import 'package:internee_lms/utils/constants.dart';

class QuizProvider extends ChangeNotifier {
  Quiz? _quiz;
  Map<String, String> _answers = {};
  int _idx = 0;
  bool _loading = false, _submitting = false, _timeUp = false, _submitted = false;
  Timer? _timer;
  int _remaining = 0;
  QuizAttempt? _lastAttempt;

  Quiz? get quiz => _quiz;
  bool get loading => _loading;
  bool get submitting => _submitting;
  bool get timeUp => _timeUp;
  bool get submitted => _submitted;
  int get remaining => _remaining;
  int get idx => _idx;
  int get total => _quiz?.questions.length ?? 0;
  bool get isLast => _idx >= total - 1;
  QuizAttempt? get lastAttempt => _lastAttempt;
  QuizQuestion? get current => total > 0 ? _quiz!.questions[_idx] : null;
  String? answerFor(String qid) => _answers[qid];
  bool isAnswered(String qid) => _answers.containsKey(qid);
  int get answeredCount => _answers.length;
  String get timerStr {
    final m = _remaining ~/ 60, s = _remaining % 60;
    return '${m.toString().padLeft(2,'0')}:${s.toString().padLeft(2,'0')}';
  }

  Future<void> load(String courseId) async {
    _loading = true; _answers = {}; _idx = 0;
    _timeUp = false; _lastAttempt = null; _submitted = false;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));

    // Build questions from curated bank in constants
    final bank = AppConstants.quizQuestions[courseId] ?? AppConstants.quizQuestions['c1']!;
    final questions = bank.asMap().entries.map((e) {
      final d = e.value;
      final opts = [...(d['wrong'] as List<String>), d['correct'] as String]..shuffle();
      return QuizQuestion(
        id: 'q_${e.key}', question: d['q'] as String,
        correctAnswer: d['correct'] as String, options: opts,
      );
    }).toList();

    _quiz = Quiz(
      id: 'quiz_$courseId', courseId: courseId,
      title: 'Course Quiz', timeLimitSeconds: 300, passingScore: 60,
      questions: questions,
    );
    _remaining = _quiz!.timeLimitSeconds;
    _startTimer();
    _loading = false; notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_submitted) { _timer?.cancel(); return; }
      if (_remaining <= 0) { _timeUp = true; _timer?.cancel(); }
      else _remaining--;
      notifyListeners();
    });
  }

  void answer(String qid, String val) { _answers[qid] = val; notifyListeners(); }
  void next() { if (!isLast) { _idx++; notifyListeners(); } }
  void prev() { if (_idx > 0) { _idx--; notifyListeners(); } }
  void jump(int i) { if (i >= 0 && i < total) { _idx = i; notifyListeners(); } }

  Future<QuizAttempt> submit(String courseId) async {
    _timer?.cancel();
    _submitting = true; notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));

    int score = 0;
    for (final q in _quiz!.questions) {
      if (_answers[q.id] == q.correctAnswer) score++;
    }
    final timeTaken = (_quiz!.timeLimitSeconds - _remaining).clamp(0, _quiz!.timeLimitSeconds);
    _lastAttempt = QuizAttempt(
      quizId: _quiz!.id, courseId: courseId, answers: Map.from(_answers),
      score: score, total: total, timeTakenSeconds: timeTaken,
      passed: total > 0 && (score / total * 100) >= _quiz!.passingScore,
      completedAt: DateTime.now(),
    );
    _submitted = true;
    _submitting = false; notifyListeners();
    return _lastAttempt!;
  }

  // Call this when navigating AWAY from quiz (back button)
  void reset() {
    _timer?.cancel();
    _quiz = null; _answers = {}; _idx = 0;
    _timeUp = false; _lastAttempt = null; _submitted = false;
    notifyListeners();
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }
}
