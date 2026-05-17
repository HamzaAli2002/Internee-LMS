// ─── Course ───────────────────────────────────────────────────────────────────
class Course {
  final String id, title, description, instructor, instructorAvatar;
  final String category, level, duration;
  final double rating;
  final int students, colorValue;
  final List<String> tags;
  final List<Lesson> lessons;

  const Course({
    required this.id, required this.title, required this.description,
    required this.instructor, required this.instructorAvatar,
    required this.category, required this.level, required this.duration,
    required this.rating, required this.students, required this.colorValue,
    required this.tags, required this.lessons,
  });

  int get totalLessons => lessons.length;

  String get thumbnail => lessons.isNotEmpty
      ? 'https://i.ytimg.com/vi/${lessons.first.youtubeId}/hqdefault.jpg'
      : '';

  factory Course.fromMap(Map<String, dynamic> m) {
    final rawLessons = (m['lessons'] as List?) ?? [];
    final lessons = rawLessons.asMap().entries.map((e) {
      final l = e.value as Map<String, dynamic>;
      return Lesson(
        id: '${m['id']}_${e.key}',
        courseId: m['id'],
        title: l['title'] ?? 'Lesson ${e.key + 1}',
        youtubeId: l['videoId'] ?? '',
        thumbnail: 'https://i.ytimg.com/vi/${l['videoId'] ?? ''}/hqdefault.jpg',
        duration: l['duration'] ?? '',
        position: e.key,
        isPreview: e.key == 0,
        description: '',
      );
    }).toList();

    return Course(
      id: m['id'], title: m['title'], description: m['description'],
      instructor: m['instructor'], instructorAvatar: m['instructorAvatar'],
      category: m['category'], level: m['level'], duration: m['duration'],
      rating: (m['rating'] as num).toDouble(), students: m['students'],
      colorValue: m['color'], tags: List<String>.from(m['tags']),
      lessons: lessons,
    );
  }
}

// ─── Lesson ───────────────────────────────────────────────────────────────────
class Lesson {
  final String id, courseId, title, description, youtubeId, thumbnail, duration;
  final int position;
  final bool isPreview;

  const Lesson({
    required this.id, required this.courseId, required this.title,
    required this.description, required this.youtubeId, required this.thumbnail,
    required this.duration, required this.position, this.isPreview = false,
  });
}

// ─── Quiz ─────────────────────────────────────────────────────────────────────
class Quiz {
  final String id, courseId, title;
  final int timeLimitSeconds, passingScore;
  final List<QuizQuestion> questions;
  const Quiz({required this.id, required this.courseId, required this.title,
      required this.timeLimitSeconds, required this.passingScore, required this.questions});
}

class QuizQuestion {
  final String id, question, correctAnswer;
  final List<String> options;
  const QuizQuestion({required this.id, required this.question,
      required this.correctAnswer, required this.options});
}

enum QuestionType { single, trueFalse }

class QuizAttempt {
  final String quizId, courseId;
  final Map<String, String> answers;
  final int score, total, timeTakenSeconds;
  final bool passed;
  final DateTime completedAt;
  const QuizAttempt({required this.quizId, required this.courseId,
      required this.answers, required this.score, required this.total,
      required this.timeTakenSeconds, required this.passed, required this.completedAt});
  double get percentage => total > 0 ? score / total * 100 : 0;
}

// ─── User ─────────────────────────────────────────────────────────────────────
class AppUser {
  final String uid, email, fullName;
  final List<String> enrolledCourses, completedCourses;
  final Map<String, double> courseProgress;   // courseId -> 0-100
  final Map<String, bool> lessonCompleted;    // lessonId -> true/false
  final List<QuizAttempt> quizHistory;
  final int points;

  const AppUser({
    required this.uid, required this.email, required this.fullName,
    required this.enrolledCourses, required this.completedCourses,
    required this.courseProgress, required this.lessonCompleted,
    required this.quizHistory, required this.points,
  });

  int get completionPct => enrolledCourses.isEmpty ? 0
      : (completedCourses.length / enrolledCourses.length * 100).round();

  bool isLessonDone(String lessonId) => lessonCompleted[lessonId] == true;
  bool hasCertificate(String courseId) => completedCourses.contains(courseId);

  AppUser copyWith({
    List<String>? enrolledCourses, List<String>? completedCourses,
    Map<String, double>? courseProgress, Map<String, bool>? lessonCompleted,
    List<QuizAttempt>? quizHistory, int? points,
  }) => AppUser(
    uid: uid, email: email, fullName: fullName,
    enrolledCourses: enrolledCourses ?? this.enrolledCourses,
    completedCourses: completedCourses ?? this.completedCourses,
    courseProgress: courseProgress ?? this.courseProgress,
    lessonCompleted: lessonCompleted ?? this.lessonCompleted,
    quizHistory: quizHistory ?? this.quizHistory,
    points: points ?? this.points,
  );
}
