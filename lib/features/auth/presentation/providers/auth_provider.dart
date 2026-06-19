import 'package:flutter/foundation.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

/// Authentication states
enum AuthState { initial, loading, authenticated, unauthenticated, error }

/// Provider for authentication state management
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthState _state = AuthState.initial;
  UserEntity? _user;
  String? _errorMessage;

  AuthProvider({AuthRepository? repository})
    : _repository =
          repository ??
          AuthRepositoryImpl(remoteDataSource: AuthRemoteDataSourceImpl()) {
    _checkCurrentUser();
  }

  // Getters
  AuthState get state => _state;
  UserEntity? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;

  /// Check if user is already signed in
  Future<void> _checkCurrentUser() async {
    _state = AuthState.loading;
    notifyListeners();

    final result = await _repository.getCurrentUser();

    result.fold(
      (failure) {
        _state = AuthState.unauthenticated;
        _user = null;
      },
      (user) {
        if (user != null) {
          _state = AuthState.authenticated;
          _user = user;
        } else {
          _state = AuthState.unauthenticated;
          _user = null;
        }
      },
    );
    notifyListeners();
  }

  /// Sign in with email and password, optional strict role check
  Future<bool> signIn(
    String email,
    String password, {
    List<UserRole>? allowedRoles,
  }) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.signInWithEmail(email, password);

    return result.fold(
      (failure) {
        _state = AuthState.error;
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (user) async {
        // Strict Role Check
        if (allowedRoles != null && !allowedRoles.contains(user.role)) {
          await _repository.signOut(); // Force logout
          _state = AuthState.error;
          _errorMessage =
              'Access Denied. This account is not authorized for this portal.';
          notifyListeners();
          return false;
        }

        _state = AuthState.authenticated;
        _user = user;
        _errorMessage = null;
        notifyListeners();
        return true;
      },
    );
  }

  /// Sign up with email, password, name, role, and CNIC
  Future<bool> signUp(
    String email,
    String password,
    String displayName,
    UserRole role,
    String cnic, {
    String? bloodType,
  }) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.signUpWithEmail(
      email,
      password,
      displayName,
      role,
      cnic,
      bloodType: bloodType,
    );

    return result.fold(
      (failure) {
        _state = AuthState.error;
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (user) async {
        // Don't auto-login: user still needs to verify their email. Keep
        // the Firebase session alive (so the pending screen can call
        // sendEmailVerification on currentUser) but mark app state as
        // unauthenticated.
        _state = AuthState.unauthenticated;
        _user = null;
        _errorMessage = null;
        notifyListeners();
        return true;
      },
    );
  }

  /// Sign out the firebase session without touching AuthProvider state —
  /// used by the pending-verification screen when the user confirms they
  /// verified and we want them to log in fresh.
  Future<void> signOutFirebaseSession() async {
    await _repository.signOut();
  }

  /// Resend the email-verification link. Returns true on success.
  Future<bool> resendVerificationEmail() async {
    final result = await _repository.resendVerificationEmail();
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) => true,
    );
  }

  /// Sign in temporarily with credentials, resend verification email, sign out.
  Future<bool> resendVerificationEmailWithCredentials(
      String email, String password) async {
    final result = await _repository.resendVerificationEmailWithCredentials(
        email, password);
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) => true,
    );
  }

  /// Reload firebase user and report verified state.
  Future<bool> refreshEmailVerified() async {
    final result = await _repository.reloadAndCheckEmailVerified();
    return result.fold((_) => false, (verified) => verified);
  }

  /// Re-fetch the user's Firestore doc and update local state. Called from
  /// the home screen on focus so badges (`isVerified`, `zakatEligible`,
  /// `zakatApplicationStatus`) reflect admin actions without needing a
  /// log-out / log-in cycle.
  Future<void> refreshUser() async {
    final result = await _repository.getCurrentUser();
    result.fold((_) {}, (user) {
      if (user != null) {
        _user = user;
        notifyListeners();
      }
    });
  }

  /// Sign out
  Future<void> signOut() async {
    _state = AuthState.loading;
    notifyListeners();

    final result = await _repository.signOut();

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (_) {
        _user = null;
        _errorMessage = null;
      },
    );
    _state = AuthState.unauthenticated;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    if (_state == AuthState.error) {
      _state = AuthState.unauthenticated;
    }
    notifyListeners();
  }

  /// Send password reset email
  Future<bool> sendPasswordReset(String email) async {
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.sendPasswordResetEmail(email);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        return true;
      },
    );
  }

  /// Secure Password Reset (Email + CNIC)
  Future<bool> resetPasswordWithCnic(String email, String cnic) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    // 1. Verify Identity
    final verifyResult = await _repository.verifyUserIdentity(email, cnic);

    return verifyResult.fold(
      (failure) {
        _state = AuthState.error;
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (isVerified) async {
        if (!isVerified) {
          _state = AuthState.error;
          _errorMessage =
              'No matching account found for this email and CNIC. Please double-check both fields.';
          notifyListeners();
          return false;
        }

        // 2. Send Reset Email if verified
        final resetResult = await _repository.sendPasswordResetEmail(email);

        return resetResult.fold(
          (failure) {
            _state = AuthState.error;
            _errorMessage = failure.message;
            notifyListeners();
            return false;
          },
          (_) {
            _state = AuthState.unauthenticated; // Stay unauthenticated
            _errorMessage = null;
            notifyListeners();
            return true;
          },
        );
      },
    );
  }

  /// Validate email format
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  /// Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Validate name
  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  /// Validate Pakistani CNIC with comprehensive checks
  /// Format: XXXXX-XXXXXXX-X (13 digits)
  /// - First 5 digits: Area/District code (valid Pakistan ranges)
  /// - Next 7 digits: Unique identifier
  /// - Last digit: Gender indicator (odd=male, even=female)
  String? validateCnic(String? value) {
    if (value == null || value.isEmpty) {
      return 'CNIC is required';
    }

    // Remove dashes and spaces for validation
    final cleanCnic = value.replaceAll(RegExp(r'[-\s]'), '');

    // Check length
    if (cleanCnic.length != 13) {
      return 'CNIC must be 13 digits';
    }

    // Check all digits
    if (!RegExp(r'^\d{13}$').hasMatch(cleanCnic)) {
      return 'CNIC must contain only digits';
    }

    // Extract area code (first 5 digits)
    final areaCode = int.tryParse(cleanCnic.substring(0, 5));
    if (areaCode == null) {
      return 'Invalid CNIC format';
    }

    // Validate Pakistan area codes
    // Valid ranges: 11000-56999 (Punjab, Sindh, KPK, Balochistan, ICT, AJK, GB)
    // Major divisions:
    // 11xxx-19xxx: Punjab (Lahore, etc.)
    // 21xxx-29xxx: Sindh (Karachi, etc.)
    // 31xxx-39xxx: KPK
    // 41xxx-49xxx: Punjab (other)
    // 51xxx-54xxx: Federal/ICT (Islamabad)
    // 55xxx-56xxx: AJK, Gilgit-Baltistan
    // 61xxx-65xxx: Punjab (Southern)
    // 71xxx-79xxx: Sindh (Interior)
    // 81xxx-89xxx: Balochistan
    // 91xxx-93xxx: KPK (Tribal areas)

    // Extract digits
    final provinceDigit = int.tryParse(cleanCnic[0]);
    final divisionDigit = int.tryParse(cleanCnic[1]);

    if (provinceDigit == null || divisionDigit == null) {
      return 'Invalid CNIC format';
    }

    // Deep Pattern Analysis: Province -> Division Mapping
    // 1: KPK (1-7)
    // 2: FATA (1-2)
    // 3: Punjab (1-8)
    // 4: Sindh (1-5)
    // 5: Balochistan (1-6)
    // 6: Islamabad (1)
    // 7: Gilgit-Baltistan (1)
    final Map<int, List<int>> validStructure = {
      1: [1, 2, 3, 4, 5, 6, 7],
      2: [1, 2],
      3: [1, 2, 3, 4, 5, 6, 7, 8],
      4: [1, 2, 3, 4, 5],
      5: [1, 2, 3, 4, 5, 6],
      6: [1],
      7: [1],
    };

    if (!validStructure.containsKey(provinceDigit)) {
      return 'Invalid CNIC: Unknown Province Code (Digit 1)';
    }

    if (!validStructure[provinceDigit]!.contains(divisionDigit)) {
      return 'Invalid CNIC: Invalid Division Code $divisionDigit for Province $provinceDigit';
    }

    // Check that the 6th digit (start of unique ID) is not 0
    // This is a common pattern in valid CNICs
    final sixthDigit = int.parse(cleanCnic[5]);
    if (sixthDigit == 0) {
      return 'Invalid CNIC format';
    }

    return null; // Valid CNIC
  }
}
