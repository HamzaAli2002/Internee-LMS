// api_service.dart
// Courses and lessons are now fully defined in constants.dart
// This service is kept for future API integration if needed.
class ApiService {
  static final ApiService _i = ApiService._();
  ApiService._();
  factory ApiService() => _i;
}
