import 'package:flutter/foundation.dart';
import 'package:internee_lms/models/models.dart';
import 'package:internee_lms/utils/constants.dart';

class CourseProvider extends ChangeNotifier {
  final List<Course> _all = AppConstants.courses.map(Course.fromMap).toList();
  String _search = '';
  String? _filterCat;
  String? _filterLevel;

  List<Course> get all => _all;
  String? get filterCat => _filterCat;
  String? get filterLevel => _filterLevel;

  List<Course> get filtered {
    return _all.where((c) {
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        if (!c.title.toLowerCase().contains(q) &&
            !c.category.toLowerCase().contains(q) &&
            !c.instructor.toLowerCase().contains(q)) return false;
      }
      if (_filterCat != null && c.category != _filterCat) return false;
      if (_filterLevel != null && c.level != _filterLevel) return false;
      return true;
    }).toList();
  }

  List<String> get categories => _all.map((c) => c.category).toSet().toList();
  List<String> get levels => ['Beginner', 'Intermediate', 'Advanced'];

  Course? byId(String id) {
    try { return _all.firstWhere((c) => c.id == id); } catch (_) { return null; }
  }

  void setSearch(String q) { _search = q; notifyListeners(); }
  void setFilter({String? cat, String? level}) {
    _filterCat = cat; _filterLevel = level; notifyListeners();
  }
  void clearFilters() { _filterCat = null; _filterLevel = null; notifyListeners(); }
}
