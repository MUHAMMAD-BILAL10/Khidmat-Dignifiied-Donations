import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/blood_donor_entity.dart';
import '../../domain/entities/blood_bank_entity.dart';
import '../../domain/repositories/blood_bank_repository.dart';
import '../datasources/blood_bank_remote_datasource.dart';
import '../models/blood_donor_model.dart';

class BloodBankRepositoryImpl implements BloodBankRepository {
  final BloodBankRemoteDataSource remoteDataSource;

  BloodBankRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, BloodDonorEntity>> registerAsDonor(
      BloodDonorEntity donor) async {
    try {
      final model = BloodDonorModel.fromEntity(donor);
      final result = await remoteDataSource.registerAsDonor(model);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, BloodDonorEntity>> updateDonorAvailability(
      String donorId, bool isAvailable) async {
    try {
      final result =
          await remoteDataSource.updateDonorAvailability(donorId, isAvailable);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<BloodDonorEntity>>> getDonors(
      {String? bloodType, String? city}) async {
    try {
      final result =
          await remoteDataSource.getDonors(bloodType: bloodType, city: city);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, BloodDonorEntity?>> getDonorByUserId(
      String userId) async {
    try {
      final result = await remoteDataSource.getDonorByUserId(userId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<BloodBankEntity>>> getBloodBanks(
      {String? city}) async {
    try {
      final result = await remoteDataSource.getBloodBanks(city: city);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> recordDonation(String donorId) async {
    try {
      await remoteDataSource.recordDonation(donorId);
      return const Right(true);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }
}
