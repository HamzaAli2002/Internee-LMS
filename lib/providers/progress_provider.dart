import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ProgressProvider extends ChangeNotifier {
  Map<String, Set<String>> _completedLessons = {}; // courseId -> lessonIds
  Map<String, int> _videoProgress = {}; // lessonId -> watched seconds

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('completed_lessons');
    if (raw != null) {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _completedLessons = map.map(
        (k, v) => MapEntry(k, Set<String>.from(v)),
      );
    }
    final vp = prefs.getString('video_progress');
    if (vp != null) {
      _videoProgress = Map<String, int>.from(jsonDecode(vp));
    }
    notifyListeners();
  }

  bool isLessonCompleted(String courseId, String lessonId) {
    return _completedLessons[courseId]?.contains(lessonId) ?? false;
  }

  Future<void> markLessonComplete(String courseId, String lessonId) async {
    _completedLessons.putIfAbsent(courseId, () => {}).add(lessonId);
    await _saveProgress();
    notifyListeners();
  }

  int getVideoProgress(String lessonId) {
    return _videoProgress[lessonId] ?? 0;
  }

  Future<void> saveVideoProgress(String lessonId, int seconds) async {
    _videoProgress[lessonId] = seconds;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('video_progress', jsonEncode(_videoProgress));
  }

  double getCourseProgress(String courseId, int totalLessons) {
    if (totalLessons == 0) return 0;
    final completed = _completedLessons[courseId]?.length ?? 0;
    return (completed / totalLessons) * 100;
  }

  int getCompletedCount(String courseId) {
    return _completedLessons[courseId]?.length ?? 0;
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final map = _completedLessons.map(
      (k, v) => MapEntry(k, v.toList()),
    );
    await prefs.setString('completed_lessons', jsonEncode(map));
  }
}
