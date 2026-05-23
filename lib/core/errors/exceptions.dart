class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'Server error occurred']);
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'Cache error occurred']);
}

class PermissionException implements Exception {
  final String message;
  PermissionException([this.message = 'Permission denied']);
}

class VoiceRecognitionException implements Exception {
  final String message;
  VoiceRecognitionException([this.message = 'Voice recognition failed']);
}

class ParseException implements Exception {
  final String message;
  ParseException([this.message = 'Failed to parse expense']);
}
