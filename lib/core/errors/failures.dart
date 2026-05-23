import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final String? code;
  final StackTrace? stackTrace;

  const Failure(this.message, {this.code, this.stackTrace});

  @override
  List<Object?> get props => [message, code, stackTrace];
}

// Database Failures
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.code, super.stackTrace});
}

class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.code, super.stackTrace});
}

class MigrationFailure extends Failure {
  const MigrationFailure(super.message, {super.code, super.stackTrace});
}

// Voice & Parsing Failures
class VoiceRecognitionFailure extends Failure {
  const VoiceRecognitionFailure(super.message, {super.code, super.stackTrace});
}

class MicrophonePermissionFailure extends Failure {
  const MicrophonePermissionFailure(super.message,
      {super.code, super.stackTrace});
}

class ParsingFailure extends Failure {
  final String? field;
  const ParsingFailure(super.message,
      {this.field, super.code, super.stackTrace});

  @override
  List<Object?> get props => [message, field, code, stackTrace];
}

class LowConfidenceFailure extends Failure {
  final double confidence;
  const LowConfidenceFailure(super.message,
      {required this.confidence, super.code, super.stackTrace});

  @override
  List<Object?> get props => [message, confidence, code, stackTrace];
}

// Network & Sync Failures (Future-ready)
class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code, super.stackTrace});
}

class SyncFailure extends Failure {
  const SyncFailure(super.message, {super.code, super.stackTrace});
}

class ConflictFailure extends Failure {
  const ConflictFailure(super.message, {super.code, super.stackTrace});
}

// Security Failures
class AuthenticationFailure extends Failure {
  const AuthenticationFailure(super.message, {super.code, super.stackTrace});
}

class BiometricFailure extends Failure {
  const BiometricFailure(super.message, {super.code, super.stackTrace});
}

class EncryptionFailure extends Failure {
  const EncryptionFailure(super.message, {super.code, super.stackTrace});
}

// Validation Failures
class ValidationFailure extends Failure {
  final Map<String, String>? errors;
  const ValidationFailure(super.message,
      {this.errors, super.code, super.stackTrace});

  @override
  List<Object?> get props => [message, errors, code, stackTrace];
}

class DuplicateFailure extends Failure {
  const DuplicateFailure(super.message, {super.code, super.stackTrace});
}

// General Failures
class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.code, super.stackTrace});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.code, super.stackTrace});
}
