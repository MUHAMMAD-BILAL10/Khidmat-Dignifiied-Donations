import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// Base UseCase interface for Clean Architecture
///
/// [Type] is the return type of the use case
/// [Params] is the parameters required by the use case
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Use when the use case doesn't need any parameters
class NoParams {
  const NoParams();
}
