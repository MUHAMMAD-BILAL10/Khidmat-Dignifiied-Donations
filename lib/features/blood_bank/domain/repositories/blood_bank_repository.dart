import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/blood_donor_entity.dart';
import '../entities/blood_bank_entity.dart';

abstract class BloodBankRepository {
  Future<Either<Failure, BloodDonorEntity>> registerAsDonor(
      BloodDonorEntity donor);

  Future<Either<Failure, BloodDonorEntity>> updateDonorAvailability(
      String donorId, bool isAvailable);

  Future<Either<Failure, List<BloodDonorEntity>>> getDonors({
    String? bloodType,
    String? city,
  });

  Future<Either<Failure, BloodDonorEntity?>> getDonorByUserId(String userId);

  Future<Either<Failure, List<BloodBankEntity>>> getBloodBanks({String? city});

  Future<Either<Failure, bool>> recordDonation(String donorId);
}
