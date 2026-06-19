import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/request_entity.dart';
import '../../domain/repositories/request_repository.dart';
import '../datasources/request_remote_datasource.dart';
import '../models/request_model.dart';

/// Implementation of RequestRepository using Firebase
class RequestRepositoryImpl implements RequestRepository {
  final RequestRemoteDataSource remoteDataSource;

  RequestRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, RequestEntity>> createRequest(
    RequestEntity request,
  ) async {
    try {
      // Cooldown-exempt categories (wedding/funeral) and admin-routed
      // (flagged) requests skip the eligibility gate — flagged requests are
      // intentionally created so an admin can review them.
      final skipEligibilityCheck =
          request.category.bypassesCooldown ||
          request.status == RequestStatus.flaggedForFraud ||
          request.status == RequestStatus.underReview;

      if (!skipEligibilityCheck) {
        final lastAidDate = await remoteDataSource.getLastAidDate(
          request.recipientId,
        );
        final isEligible = RequestModel.isEligibleForAid(
          lastAidDate,
          category: request.category,
        );
        if (!isEligible) {
          final nextEligible = RequestModel.getNextEligibleDate(lastAidDate);
          return Left(
            EligibilityFailure(
              message: 'You can only request aid once every 4 months.',
              nextEligibleDate: nextEligible,
            ),
          );
        }
      }

      final requestModel = RequestModel.fromEntity(request);
      final createdRequest = await remoteDataSource.createRequest(requestModel);
      return Right(createdRequest);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<RequestEntity>>> getOpenRequests() async {
    try {
      final requests = await remoteDataSource.getOpenRequests();
      return Right(requests);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<RequestEntity>>> getRequestsByRecipient(
    String recipientId,
  ) async {
    try {
      final requests = await remoteDataSource.getRequestsByRecipient(
        recipientId,
      );
      return Right(requests);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, RequestEntity>> getRequestById(
    String requestId,
  ) async {
    try {
      final request = await remoteDataSource.getRequestById(requestId);
      return Right(request);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, RequestEntity>> updateRequestStatus(
    String requestId,
    RequestStatus newStatus, {
    String? donorId,
  }) async {
    try {
      final updatedRequest = await remoteDataSource.updateRequestStatus(
        requestId,
        newStatus,
        donorId: donorId,
      );
      return Right(updatedRequest);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> checkUserEligibility(String userId) async {
    try {
      final lastAidDate = await remoteDataSource.getLastAidDate(userId);
      final isEligible = RequestModel.isEligibleForAid(lastAidDate);

      if (!isEligible) {
        final nextEligible = RequestModel.getNextEligibleDate(lastAidDate);
        return Left(
          EligibilityFailure(
            message: 'You can only request aid once every 4 months.',
            nextEligibleDate: nextEligible,
          ),
        );
      }

      return const Right(true);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> markExpiredRequests() async {
    try {
      final count = await remoteDataSource.markExpiredRequests();
      return Right(count);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<RequestEntity>>> getRequestsByDonor(
    String donorId,
  ) async {
    try {
      final requests = await remoteDataSource.getRequestsByDonor(donorId);
      return Right(requests);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }
}
