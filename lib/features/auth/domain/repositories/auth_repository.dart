import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';

/// Abstract repository interface for authentication
abstract class AuthRepository {
  /// Sign in with email and password
  Future<Either<Failure, UserEntity>> signInWithEmail(
    String email,
    String password,
  );

  /// Sign up with email, password, display name, role, and CNIC
  Future<Either<Failure, UserEntity>> signUpWithEmail(
    String email,
    String password,
    String displayName,
    UserRole role,
    String cnic, {
    String? bloodType,
  });

  /// Sign out the current user
  Future<Either<Failure, void>> signOut();

  /// Get current authenticated user
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Send password reset email
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Stream of auth state changes
  Stream<UserEntity?> get authStateChanges;

  /// Verify user identity by Email and CNIC
  Future<Either<Failure, bool>> verifyUserIdentity(String email, String cnic);

  /// Resend the email-verification link to the currently signed-in user.
  Future<Either<Failure, void>> resendVerificationEmail();

  /// Reload the Firebase user and report whether the email is now verified.
  Future<Either<Failure, bool>> reloadAndCheckEmailVerified();

  /// Sign in temporarily with credentials, resend verification email, sign out.
  Future<Either<Failure, void>> resendVerificationEmailWithCredentials(
      String email, String password);
}
