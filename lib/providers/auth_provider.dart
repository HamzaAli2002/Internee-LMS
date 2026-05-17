import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:internee_lms/models/models.dart';

class AuthProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  AppUser? _user;
  bool _loading = true;
  String? _error;

  AppUser? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isAuth => _user != null;

  AuthProvider() {
    _init();
  }

  // ── Listen to Firebase auth state ─────────────────────────────────────────
  void _init() {
    _auth.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser == null) {
        _user = null;
        _loading = false;
        notifyListeners();
      } else {
        await _loadUserFromFirestore(firebaseUser.uid);
      }
    });
  }

  Future<void> _loadUserFromFirestore(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        _user = _fromMap(uid, doc.data()!);
      } else {
        // First time — create user doc
        final fb = _auth.currentUser!;
        _user = AppUser(
          uid: uid,
          email: fb.email ?? '',
          fullName: fb.displayName ?? fb.email?.split('@').first ?? '',
          enrolledCourses: [],
          completedCourses: [],
          courseProgress: {},
          lessonCompleted: {},
          quizHistory: [],
          points: 0,
        );
        await _db.collection('users').doc(uid).set(_toMap(_user!));
      }
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  // ── Login ──────────────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _parseError(e.code);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  // ── Register ───────────────────────────────────────────────────────────────
  Future<bool> register(String name, String email, String password) async {
    if (name.length < 2 || email.isEmpty || password.length < 6) {
      _error = 'Please fill all fields correctly.';
      notifyListeners();
      return false;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      await cred.user!.updateDisplayName(name);
      // Firestore doc create hoga _init() listener se
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _parseError(e.code);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    _user = null;
    notifyListeners();
    await _auth.signOut();
  }

  // ── Enroll ─────────────────────────────────────────────────────────────────
  Future<void> enroll(String courseId) async {
    if (_user == null || _user!.enrolledCourses.contains(courseId)) return;
    final enrolled = [..._user!.enrolledCourses, courseId];
    _user =
        _user!.copyWith(enrolledCourses: enrolled, points: _user!.points + 10);
    notifyListeners();
    await _db.collection('users').doc(_user!.uid).update({
      'enrolledCourses': enrolled,
      'points': _user!.points,
    });
  }

  // ── Complete Lesson ────────────────────────────────────────────────────────
  Future<void> completeLesson(
      String courseId, String lessonId, List<String> allLessonIds) async {
    if (_user == null) return;
    if (_user!.lessonCompleted[lessonId] == true) return;

    final lc = Map<String, bool>.from(_user!.lessonCompleted)
      ..[lessonId] = true;
    final done = allLessonIds.where((id) => lc[id] == true).length;
    final pct = allLessonIds.isEmpty ? 0.0 : (done / allLessonIds.length * 100);
    final cp = Map<String, double>.from(_user!.courseProgress)
      ..[courseId] = pct;

    List<String> completed = [..._user!.completedCourses];
    int pts = _user!.points + 5;
    if (pct >= 100 && !completed.contains(courseId)) {
      completed.add(courseId);
      pts += 50;
    }

    _user = _user!.copyWith(
        lessonCompleted: lc,
        courseProgress: cp,
        completedCourses: completed,
        points: pts);
    notifyListeners();

    // Save to Firestore
    await _db.collection('users').doc(_user!.uid).update({
      'lessonCompleted': lc,
      'courseProgress': cp,
      'completedCourses': completed,
      'points': pts,
    });
  }

  // ── Save Quiz Attempt ──────────────────────────────────────────────────────
  Future<void> saveQuizAttempt(QuizAttempt attempt) async {
    if (_user == null) return;
    final history = [..._user!.quizHistory, attempt];
    int pts = _user!.points;
    if (attempt.passed) pts += 20;
    _user = _user!.copyWith(quizHistory: history, points: pts);
    notifyListeners();

    // Save to Firestore
    await _db.collection('users').doc(_user!.uid).update({
      'points': pts,
      'quizHistory': history
          .map((a) => {
                'quizId': a.quizId,
                'courseId': a.courseId,
                'score': a.score,
                'total': a.total,
                'passed': a.passed,
                'timeTaken': a.timeTakenSeconds,
                'completedAt': a.completedAt.toIso8601String(),
              })
          .toList(),
    });
  }

  Future<void> addPoints(int pts) async {
    if (_user == null) return;
    _user = _user!.copyWith(points: _user!.points + pts);
    notifyListeners();
    await _db
        .collection('users')
        .doc(_user!.uid)
        .update({'points': _user!.points});
  }

  // ── Serialization ──────────────────────────────────────────────────────────
  String _parseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'Account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  Map<String, dynamic> _toMap(AppUser u) => {
        'uid': u.uid,
        'email': u.email,
        'fullName': u.fullName,
        'enrolledCourses': u.enrolledCourses,
        'completedCourses': u.completedCourses,
        'courseProgress': u.courseProgress,
        'lessonCompleted': u.lessonCompleted,
        'points': u.points,
        'quizHistory': u.quizHistory
            .map((a) => {
                  'quizId': a.quizId,
                  'courseId': a.courseId,
                  'score': a.score,
                  'total': a.total,
                  'passed': a.passed,
                  'timeTaken': a.timeTakenSeconds,
                  'completedAt': a.completedAt.toIso8601String(),
                })
            .toList(),
      };

  AppUser _fromMap(String uid, Map<String, dynamic> m) => AppUser(
        uid: uid,
        email: m['email'] ?? '',
        fullName: m['fullName'] ?? '',
        enrolledCourses: List<String>.from(m['enrolledCourses'] ?? []),
        completedCourses: List<String>.from(m['completedCourses'] ?? []),
        courseProgress: Map<String, double>.from((m['courseProgress'] ?? {})
            .map((k, v) => MapEntry(k, (v as num).toDouble()))),
        lessonCompleted: Map<String, bool>.from(m['lessonCompleted'] ?? {}),
        points: m['points'] ?? 0,
        quizHistory: ((m['quizHistory'] ?? []) as List)
            .where((a) => a != null && a is Map<String, dynamic>)
            .map((a) => QuizAttempt(
                  quizId: a['quizId'] ?? '',
                  courseId: a['courseId'] ?? '',
                  answers: {},
                  score: a['score'] ?? 0,
                  total: a['total'] ?? 0,
                  passed: a['passed'] ?? false,
                  timeTakenSeconds: a['timeTaken'] ?? 0,
                  completedAt: DateTime.tryParse(a['completedAt'] ?? '') ??
                      DateTime.now(),
                ))
            .toList(),
      );
}
