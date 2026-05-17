class Quiz {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final List<QuizQuestion> questions;
  final int timeLimitSeconds; // 0 = no limit
  final int passingScore; // percentage e.g. 70
  final int maxAttempts; // 0 = unlimited

  const Quiz({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    required this.questions,
    required this.timeLimitSeconds,
    required this.passingScore,
    required this.maxAttempts,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) => Quiz(
    id: json['id'] ?? '',
    courseId: json['course_id'] ?? '',
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    questions: (json['questions'] as List? ?? [])
        .map((q) => QuizQuestion.fromJson(q))
        .toList(),
    timeLimitSeconds: json['time_limit_seconds'] ?? 0,
    passingScore: json['passing_score'] ?? 70,
    maxAttempts: json['max_attempts'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'course_id': courseId,
    'title': title,
    'description': description,
    'questions': questions.map((q) => q.toJson()).toList(),
    'time_limit_seconds': timeLimitSeconds,
    'passing_score': passingScore,
    'max_attempts': maxAttempts,
  };
}

class QuizQuestion {
  final String id;
  final String question;
  final QuestionType type;
  final List<String> options;
  final dynamic correctAnswer; // int for single, List<int> for multiple
  final String? explanation;
  final int points;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.type,
    required this.options,
    required this.correctAnswer,
    this.explanation,
    required this.points,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
    id: json['id'] ?? '',
    question: json['question'] ?? '',
    type: QuestionType.values.firstWhere(
      (e) => e.name == (json['type'] ?? 'single'),
      orElse: () => QuestionType.single,
    ),
    options: List<String>.from(json['options'] ?? []),
    correctAnswer: json['correct_answer'],
    explanation: json['explanation'],
    points: json['points'] ?? 1,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'question': question,
    'type': type.name,
    'options': options,
    'correct_answer': correctAnswer,
    'explanation': explanation,
    'points': points,
  };
}

enum QuestionType { single, multiple, truefalse }

class QuizAttempt {
  final String id;
  final String quizId;
  final String userId;
  final Map<String, dynamic> answers; // questionId -> answer
  final int score;
  final int totalPoints;
  final bool passed;
  final DateTime completedAt;
  final int timeTakenSeconds;

  const QuizAttempt({
    required this.id,
    required this.quizId,
    required this.userId,
    required this.answers,
    required this.score,
    required this.totalPoints,
    required this.passed,
    required this.completedAt,
    required this.timeTakenSeconds,
  });

  double get percentage => totalPoints > 0 ? (score / totalPoints) * 100 : 0;

  factory QuizAttempt.fromJson(Map<String, dynamic> json) => QuizAttempt(
    id: json['id'] ?? '',
    quizId: json['quiz_id'] ?? '',
    userId: json['user_id'] ?? '',
    answers: Map<String, dynamic>.from(json['answers'] ?? {}),
    score: json['score'] ?? 0,
    totalPoints: json['total_points'] ?? 0,
    passed: json['passed'] ?? false,
    completedAt: DateTime.tryParse(json['completed_at'] ?? '') ?? DateTime.now(),
    timeTakenSeconds: json['time_taken_seconds'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'quiz_id': quizId,
    'user_id': userId,
    'answers': answers,
    'score': score,
    'total_points': totalPoints,
    'passed': passed,
    'completed_at': completedAt.toIso8601String(),
    'time_taken_seconds': timeTakenSeconds,
  };
}
