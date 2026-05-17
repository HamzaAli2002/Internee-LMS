class AppUser {
  final String uid;
  final String email;
  final String fullName;
  final String? profilePhoto;
  final String? phone;
  final String? bio;
  final List<String> enrolledCourses;
  final List<String> completedCourses;
  final Map<String, double> courseProgress; // courseId -> percentage
  final List<String> certificates;
  final int totalPoints;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.email,
    required this.fullName,
    this.profilePhoto,
    this.phone,
    this.bio,
    required this.enrolledCourses,
    required this.completedCourses,
    required this.courseProgress,
    required this.certificates,
    required this.totalPoints,
    required this.createdAt,
  });

  int get completionPercentage {
    if (enrolledCourses.isEmpty) return 0;
    return ((completedCourses.length / enrolledCourses.length) * 100).round();
  }

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    uid: json['uid'] ?? '',
    email: json['email'] ?? '',
    fullName: json['full_name'] ?? '',
    profilePhoto: json['profile_photo'],
    phone: json['phone'],
    bio: json['bio'],
    enrolledCourses: List<String>.from(json['enrolled_courses'] ?? []),
    completedCourses: List<String>.from(json['completed_courses'] ?? []),
    courseProgress: Map<String, double>.from(
      (json['course_progress'] ?? {}).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
    ),
    certificates: List<String>.from(json['certificates'] ?? []),
    totalPoints: json['total_points'] ?? 0,
    createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'email': email,
    'full_name': fullName,
    'profile_photo': profilePhoto,
    'phone': phone,
    'bio': bio,
    'enrolled_courses': enrolledCourses,
    'completed_courses': completedCourses,
    'course_progress': courseProgress,
    'certificates': certificates,
    'total_points': totalPoints,
    'created_at': createdAt.toIso8601String(),
  };

  AppUser copyWith({
    String? fullName,
    String? profilePhoto,
    String? phone,
    String? bio,
    List<String>? enrolledCourses,
    List<String>? completedCourses,
    Map<String, double>? courseProgress,
    List<String>? certificates,
    int? totalPoints,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      fullName: fullName ?? this.fullName,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      enrolledCourses: enrolledCourses ?? this.enrolledCourses,
      completedCourses: completedCourses ?? this.completedCourses,
      courseProgress: courseProgress ?? this.courseProgress,
      certificates: certificates ?? this.certificates,
      totalPoints: totalPoints ?? this.totalPoints,
      createdAt: createdAt,
    );
  }
}
