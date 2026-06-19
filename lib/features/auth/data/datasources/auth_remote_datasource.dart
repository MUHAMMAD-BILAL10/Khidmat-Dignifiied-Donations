import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';
import '../../domain/entities/user_entity.dart';

/// Abstract interface for auth data source
abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithEmail(String email, String password);
  Future<UserModel> signUpWithEmail(
    String email,
    String password,
    String displayName,
    UserRole role,
    String cnic, {
    String? bloodType,
  });
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
  Future<bool> isCnicUnique(String cnic);
  Future<void> sendPasswordResetEmail(String email);
  Future<bool> verifyUserIdentity(String email, String cnic);
  Future<void> resendVerificationEmail();
  Future<bool> reloadAndCheckEmailVerified();
  Future<void> resendVerificationEmailWithCredentials(
      String email, String password);
  Stream<User?> get authStateChanges;
}

/// Firebase implementation of auth data source
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSourceImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  @override
  Future<bool> isCnicUnique(String cnic) async {
    final snapshot = await _firestore
        .collection('users')
        .where('cnic', isEqualTo: cnic)
        .limit(1)
        .get();
    return snapshot.docs.isEmpty;
  }

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw AuthException('Sign in failed');
      }

      // Email-verification gate. Admin email bypasses so the admin
      // portal stays usable.
      final fbUser = credential.user!;
      final isAdminEmail = fbUser.email == 'admin@gmail.com';
      if (!isAdminEmail && !fbUser.emailVerified) {
        // Do NOT resend here — sending a new link invalidates any previous
        // link the user may still have in their inbox/spam.
        await _firebaseAuth.signOut();
        throw AuthException(
          'Please verify your email before logging in. Check your inbox (and spam folder) for the verification link.',
        );
      }

      // Fetch user data from Firestore
      final userDoc = await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .get();

      if (userDoc.exists && userDoc.data() != null) {
        return UserModel.fromFirestore(userDoc.data()!, userDoc.id);
      }

      // Return basic user if no Firestore document (shouldn't happen normally)
      throw AuthException('User profile not found. Please sign up first.');
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(e.toString());
    }
  }

  @override
  Future<UserModel> signUpWithEmail(
    String email,
    String password,
    String displayName,
    UserRole role,
    String cnic, {
    String? bloodType,
  }) async {
    try {
      // First check if CNIC is unique
      final cnicIsUnique = await isCnicUnique(cnic);
      if (!cnicIsUnique) {
        throw AuthException('An account with this CNIC already exists');
      }

      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw AuthException('Sign up failed');
      }

      // Update display name
      await credential.user!.updateDisplayName(displayName);

      // Send verification email. Surface failures so the UI can prompt
      // the user to resend rather than silently delivering no link.
      try {
        await credential.user!.sendEmailVerification();
      } on FirebaseAuthException catch (e) {
        // Non-fatal — account is created. Caller should surface a resend prompt.
        throw AuthException(
          'Account created but verification email failed to send: ${_getAuthErrorMessage(e.code)}. Please use "Resend verification email" on the login screen.',
        );
      }

      // Generate anonymous ID
      final anonymousId = Random().nextInt(9000) + 1000;

      // Create user model with CNIC and bloodType
      final userModel = UserModel(
        id: credential.user!.uid,
        email: email.trim(),
        displayName: displayName,
        role: email.trim() == 'admin@gmail.com' ? UserRole.admin : role,
        cnic: cnic,
        bloodType: bloodType,
        phone: credential.user!.phoneNumber,
        isVerified: credential.user!.emailVerified,
        anonymousId: anonymousId,
        createdAt: DateTime.now(),
      );

      // Save to Firestore
      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(userModel.toFirestore());

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw AuthException('Sign out failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser == null) return null;

      // Cold-start gate: if the user closed the app on the verification-
      // pending screen, drop them at login next launch instead of
      // auto-signing in. Admin email bypasses.
      final isAdminEmail = firebaseUser.email == 'admin@gmail.com';
      if (!isAdminEmail && !firebaseUser.emailVerified) {
        await _firebaseAuth.signOut();
        return null;
      }

      // Fetch user data from Firestore
      final userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (userDoc.exists && userDoc.data() != null) {
        return UserModel.fromFirestore(userDoc.data()!, userDoc.id);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return 'Authentication failed. Please try again';
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw AuthException('Failed to send reset email: ${e.toString()}');
    }
  }

  @override
  Future<void> resendVerificationEmail() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw AuthException('You must be signed in to resend.');
    }
    if (user.emailVerified) {
      throw AuthException('Your email is already verified.');
    }
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw AuthException('Failed to send verification email: ${e.toString()}');
    }
  }

  @override
  Future<bool> reloadAndCheckEmailVerified() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return false;
    await user.reload();
    return _firebaseAuth.currentUser?.emailVerified ?? false;
  }

  @override
  Future<void> resendVerificationEmailWithCredentials(
      String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) throw AuthException('Sign in failed');
      if (user.emailVerified) {
        await _firebaseAuth.signOut();
        throw AuthException('Your email is already verified. Please log in.');
      }
      await user.sendEmailVerification();
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      await _firebaseAuth.signOut();
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      if (e is AuthException) rethrow;
      await _firebaseAuth.signOut();
      throw AuthException(e.toString());
    }
  }

  @override
  Future<bool> verifyUserIdentity(String email, String cnic) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.trim())
          .where('cnic', isEqualTo: cnic.trim())
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw AuthException('Failed to verify identity: ${e.toString()}');
    }
  }
}
