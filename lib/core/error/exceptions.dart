/// Custom exceptions for the Khidmat app
library;

class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'A server error occurred']);

  @override
  String toString() => 'ServerException: $message';
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'A cache error occurred']);

  @override
  String toString() => 'CacheException: $message';
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'A network error occurred']);

  @override
  String toString() => 'NetworkException: $message';
}

class EligibilityException implements Exception {
  final String message;
  final DateTime? nextEligibleDate;

  EligibilityException({required this.message, this.nextEligibleDate});

  @override
  String toString() => 'EligibilityException: $message';
}

class AuthException implements Exception {
  final String message;
  AuthException([this.message = 'An authentication error occurred']);

  @override
  String toString() => 'AuthException: $message';
}
