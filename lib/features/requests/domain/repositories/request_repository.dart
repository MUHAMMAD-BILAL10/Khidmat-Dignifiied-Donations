import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/request_entity.dart';

/// Repository interface for Request operations
/// This defines the contract that the data layer must implement
abstract class RequestRepository {
  /// Create a new aid request
  /// Returns the created request or a failure
  Future<Either<Failure, RequestEntity>> createRequest(RequestEntity request);

  /// Get all open requests (for donors to browse)
  Future<Either<Failure, List<RequestEntity>>> getOpenRequests();

  /// Get requests by recipient ID
  Future<Either<Failure, List<RequestEntity>>> getRequestsByRecipient(
    String recipientId,
  );

  /// Get a single request by ID
  Future<Either<Failure, RequestEntity>> getRequestById(String requestId);

  /// Update request status (e.g., when matched or completed)
  Future<Either<Failure, RequestEntity>> updateRequestStatus(
    String requestId,
    RequestStatus newStatus, {
    String? donorId,
  });

  /// Check if user is eligible to create a new request
  /// Returns true if eligible, or an EligibilityFailure with next eligible date
  Future<Either<Failure, bool>> checkUserEligibility(String userId);

  /// Mark expired requests (called by Cloud Function or scheduled task)
  Future<Either<Failure, int>> markExpiredRequests();

  /// Get requests matched with a specific donor
  Future<Either<Failure, List<RequestEntity>>> getRequestsByDonor(
    String donorId,
  );
}
