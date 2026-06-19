import 'package:flutter/foundation.dart';

/// Abstract failure class for Clean Architecture error handling
@immutable
abstract class Failure {
  final String message;
  final int? code;

  const Failure({required this.message, this.code});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          code == other.code;

  @override
  int get hashCode => message.hashCode ^ code.hashCode;
}

/// Failure when server request fails
class ServerFailure extends Failure {
  const ServerFailure({super.message = 'Server error occurred', super.code});
}

/// Failure when network is unavailable
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection', super.code});
}

/// Failure when user is not eligible for aid (4-month rule violation)
class EligibilityFailure extends Failure {
  final DateTime? nextEligibleDate;

  const EligibilityFailure({
    required super.message,
    this.nextEligibleDate,
    super.code,
  });

  /// Calculate days remaining until eligible
  int get daysRemaining {
    if (nextEligibleDate == null) return 0;
    final difference = nextEligibleDate!.difference(DateTime.now());
    return difference.inDays > 0 ? difference.inDays : 0;
  }
}

/// Failure when cache operation fails
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache error occurred', super.code});
}

/// Failure when authentication fails
class AuthFailure extends Failure {
  const AuthFailure({super.message = 'Authentication failed', super.code});
}

/// Generic unexpected failure
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred',
    super.code,
  });
}
