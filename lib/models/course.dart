// models/course.dart
class Course {
  final String id;
  final String title;
  final String description;
  final String thumbnail;
  final String category;
  final String instructor;
  final String instructorAvatar;
  final double rating;
  final int reviewCount;
  final int enrolledCount;
  final int totalLessons;
  final int totalQuizzes;
  final String duration; // e.g. "12h 30m"
  final String level; // Beginner, Intermediate, Advanced
  final List<String> tags;
  final List<CourseSection> sections;
  final bool isFree;
  final double? price;
  final String? youtubePlaylistId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnail,
    required this.category,
    required this.instructor,
    required this.instructorAvatar,
    required this.rating,
    required this.reviewCount,
    required this.enrolledCount,
    required this.totalLessons,
    required this.totalQuizzes,
    required this.duration,
    required this.level,
    required this.tags,
    required this.sections,
    required this.isFree,
    this.price,
    this.youtubePlaylistId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      category: json['category'] ?? '',
      instructor: json['instructor'] ?? '',
      instructorAvatar: json['instructor_avatar'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['review_count'] ?? 0,
      enrolledCount: json['enrolled_count'] ?? 0,
      totalLessons: json['total_lessons'] ?? 0,
      totalQuizzes: json['total_quizzes'] ?? 0,
      duration: json['duration'] ?? '',
      level: json['level'] ?? 'Beginner',
      tags: List<String>.from(json['tags'] ?? []),
      sections: (json['sections'] as List? ?? [])
          .map((s) => CourseSection.fromJson(s))
          .toList(),
      isFree: json['is_free'] ?? true,
      price: json['price']?.toDouble(),
      youtubePlaylistId: json['youtube_playlist_id'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'thumbnail': thumbnail,
    'category': category,
    'instructor': instructor,
    'instructor_avatar': instructorAvatar,
    'rating': rating,
    'review_count': reviewCount,
    'enrolled_count': enrolledCount,
    'total_lessons': totalLessons,
    'total_quizzes': totalQuizzes,
    'duration': duration,
    'level': level,
    'tags': tags,
    'sections': sections.map((s) => s.toJson()).toList(),
    'is_free': isFree,
    'price': price,
    'youtube_playlist_id': youtubePlaylistId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}

class CourseSection {
  final String id;
  final String title;
  final List<Lesson> lessons;
  final String? quizId;

  const CourseSection({
    required this.id,
    required this.title,
    required this.lessons,
    this.quizId,
  });

  factory CourseSection.fromJson(Map<String, dynamic> json) => CourseSection(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    lessons: (json['lessons'] as List? ?? [])
        .map((l) => Lesson.fromJson(l))
        .toList(),
    quizId: json['quiz_id'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'lessons': lessons.map((l) => l.toJson()).toList(),
    'quiz_id': quizId,
  };
}

class Lesson {
  final String id;
  final String title;
  final String description;
  final LessonType type;
  final String? videoUrl;
  final String? youtubeVideoId;
  final String? content; // HTML content for text lessons
  final int durationSeconds;
  final bool isFree; // Preview available
  final List<String> resources; // Download links

  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.videoUrl,
    this.youtubeVideoId,
    this.content,
    required this.durationSeconds,
    required this.isFree,
    required this.resources,
  });

  String get durationFormatted {
    final m = durationSeconds ~/ 60;
    final s = durationSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    type: LessonType.values.firstWhere(
      (e) => e.name == (json['type'] ?? 'video'),
      orElse: () => LessonType.video,
    ),
    videoUrl: json['video_url'],
    youtubeVideoId: json['youtube_video_id'],
    content: json['content'],
    durationSeconds: json['duration_seconds'] ?? 0,
    isFree: json['is_free'] ?? false,
    resources: List<String>.from(json['resources'] ?? []),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'type': type.name,
    'video_url': videoUrl,
    'youtube_video_id': youtubeVideoId,
    'content': content,
    'duration_seconds': durationSeconds,
    'is_free': isFree,
    'resources': resources,
  };
}

enum LessonType { video, youtube, text, pdf }
