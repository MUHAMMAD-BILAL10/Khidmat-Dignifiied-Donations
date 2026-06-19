import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/request_model.dart';
import '../../domain/entities/request_entity.dart';
import '../../domain/repositories/request_repository.dart';

/// Request state for the provider
enum RequestState { initial, loading, success, error }

/// Provider for managing request state and business logic
class RequestProvider extends ChangeNotifier {
  final RequestRepository _repository;

  RequestProvider({required RequestRepository repository})
    : _repository = repository;

  // ============== STATE ==============
  RequestState _state = RequestState.initial;
  RequestState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<RequestEntity> _openRequests = [];
  List<RequestEntity> get openRequests => _openRequests;

  List<RequestEntity> _userRequests = [];
  List<RequestEntity> get userRequests => _userRequests;

  List<RequestEntity> _donorDonations = [];
  List<RequestEntity> get donorDonations => _donorDonations;

  RequestEntity? _currentRequest;
  RequestEntity? get currentRequest => _currentRequest;

  bool _isEligible = true;
  bool get isEligible => _isEligible;

  DateTime? _nextEligibleDate;
  DateTime? get nextEligibleDate => _nextEligibleDate;

  int _daysUntilEligible = 0;
  int get daysUntilEligible => _daysUntilEligible;

  // Form state
  RequestCategory _selectedCategory = RequestCategory.money;
  RequestCategory get selectedCategory => _selectedCategory;

  String _title = '';
  String get title => _title;

  String _description = '';
  String get description => _description;

  List<String> _proofImageUrls = [];
  List<String> get proofImageUrls => _proofImageUrls;

  UrgencyLevel _urgencyLevel = UrgencyLevel.normal;
  UrgencyLevel get urgencyLevel => _urgencyLevel;

  // Zakat eligibility flag
  bool _isZakatEligible = false;
  bool get isZakatEligible => _isZakatEligible;

  // Blood donation specific fields
  String? _bloodTypeRequired;
  String? get bloodTypeRequired => _bloodTypeRequired;

  int _bloodUnitsRequired = 1;
  int get bloodUnitsRequired => _bloodUnitsRequired;

  // Geo-tagging (optional)
  double? _latitude;
  double? get latitude => _latitude;
  double? _longitude;
  double? get longitude => _longitude;
  bool get hasLocation => _latitude != null && _longitude != null;

  // ============== FORM METHODS ==============

  void setCategory(RequestCategory category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setTitle(String title) {
    _title = title;
    notifyListeners();
  }

  void setDescription(String description) {
    _description = description;
    notifyListeners();
  }

  void addProofImage(String imageUrl) {
    _proofImageUrls = [..._proofImageUrls, imageUrl];
    notifyListeners();
  }

  void removeProofImage(int index) {
    _proofImageUrls = [..._proofImageUrls]..removeAt(index);
    notifyListeners();
  }

  void setUrgencyLevel(UrgencyLevel level) {
    _urgencyLevel = level;
    notifyListeners();
  }

  void setZakatEligible(bool value) {
    _isZakatEligible = value;
    notifyListeners();
  }

  void setBloodTypeRequired(String? bloodType) {
    _bloodTypeRequired = bloodType;
    notifyListeners();
  }

  void setBloodUnitsRequired(int units) {
    _bloodUnitsRequired = units;
    notifyListeners();
  }

  void setLocation(double lat, double lng) {
    _latitude = lat;
    _longitude = lng;
    notifyListeners();
  }

  void clearLocation() {
    _latitude = null;
    _longitude = null;
    notifyListeners();
  }

  void resetForm() {
    _selectedCategory = RequestCategory.money;
    _title = '';
    _description = '';
    _proofImageUrls = [];
    _urgencyLevel = UrgencyLevel.normal;
    _isZakatEligible = false;
    _bloodTypeRequired = null;
    _bloodUnitsRequired = 1;
    _latitude = null;
    _longitude = null;
    notifyListeners();
  }

  // ============== VALIDATION ==============

  bool get isFormValid {
    // Blood requests require blood type
    if (_selectedCategory == RequestCategory.blood &&
        _bloodTypeRequired == null) {
      return false;
    }
    return _title.trim().isNotEmpty && _description.trim().isNotEmpty;
  }

  // ============== ELIGIBILITY CHECK ==============

  /// Check if user is eligible to create a new request.
  ///
  /// Wedding/Funeral categories bypass the cooldown.
  Future<bool> checkEligibility(
    String userId,
    DateTime? lastAidDate, {
    RequestCategory? category,
  }) async {
    _isEligible = RequestModel.isEligibleForAid(
      lastAidDate,
      category: category,
    );

    if (!_isEligible) {
      _nextEligibleDate = RequestModel.getNextEligibleDate(lastAidDate);
      _daysUntilEligible = RequestModel.getDaysUntilEligible(lastAidDate);
    } else {
      _nextEligibleDate = null;
      _daysUntilEligible = 0;
    }

    notifyListeners();
    return _isEligible;
  }

  /// Rule-based fraud detector. Returns a human-readable reason if the
  /// request should be flagged for admin review, otherwise null.
  String? _detectFraudReason({
    required DateTime? lastAidDate,
    required RequestCategory category,
    required UrgencyLevel urgency,
  }) {
    // Rule 1: cooldown bypass without a valid Wedding/Funeral exception.
    final cooldownEligible = RequestModel.isEligibleForAid(
      lastAidDate,
      category: null, // ignore exception to detect bypass attempts
    );
    if (!cooldownEligible && !category.bypassesCooldown) {
      return 'Possible cooldown bypass: recipient is within the '
          '${AppConstants.kAidCooldownMonths}-month cooldown but submitted a '
          'non-exempt request (${category.displayName}).';
    }

    // Rule 2: high-risk monetary request heuristic
    // (money + critical urgency, until an explicit amount field is added).
    if (category == RequestCategory.money &&
        urgency == UrgencyLevel.critical) {
      return 'High-risk monetary request flagged for review '
          '(critical urgency above PKR ${AppConstants.kFraudAmountThresholdPKR.toInt()} threshold).';
    }

    return null;
  }

  // ============== API METHODS ==============

  /// Submit a new aid request.
  ///
  /// The 4-month cooldown is enforced here, but Wedding/Funeral categories
  /// bypass it entirely (proposal exceptions). When the rule-based fraud
  /// detector finds a violation that is NOT a valid exception (e.g. the user
  /// is trying to bypass the cooldown via a non-exempt category, or a
  /// high-risk monetary request), the request is still created — but with
  /// status [RequestStatus.flaggedForFraud] so an admin can review it.
  Future<void> submitRequest({
    required String recipientId,
    required DateTime? lastAidDate,
  }) async {
    if (!isFormValid) {
      _state = RequestState.error;
      _errorMessage = 'Please complete all required fields.';
      notifyListeners();
      return;
    }

    // Refresh the public eligibility flag for the UI (respects exceptions).
    await checkEligibility(
      recipientId,
      lastAidDate,
      category: _selectedCategory,
    );

    // Rule-based fraud detection. If non-null, soft-route to admin instead
    // of failing. Wedding/Funeral exceptions naturally produce no reason.
    final fraudReason = _detectFraudReason(
      lastAidDate: lastAidDate,
      category: _selectedCategory,
      urgency: _urgencyLevel,
    );
    final flagged = fraudReason != null;

    _state = RequestState.loading;
    _errorMessage = null;
    notifyListeners();

    final now = DateTime.now();
    final request = RequestEntity(
      id: '', // Will be generated by Firestore
      recipientId: recipientId,
      category: _selectedCategory,
      title: _title.trim(),
      description: _description.trim(),
      status: flagged ? RequestStatus.flaggedForFraud : RequestStatus.open,
      symbolicPriceToken: 0, // No symbolic token required
      urgencyLevel: _urgencyLevel,
      proofImageUrls: _proofImageUrls,
      createdAt: now,
      expiresAt: now.add(const Duration(days: AppConstants.kRequestExpiryDays)),
      isSpecialCase: _selectedCategory.bypassesCooldown,
      isZakatEligible: _isZakatEligible,
      bloodTypeRequired: _selectedCategory == RequestCategory.blood
          ? _bloodTypeRequired
          : null,
      bloodUnitsRequired: _selectedCategory == RequestCategory.blood
          ? _bloodUnitsRequired
          : null,
      latitude: _latitude,
      longitude: _longitude,
      flagReason: fraudReason,
    );

    final result = await _repository.createRequest(request);

    result.fold(
      (failure) {
        _state = RequestState.error;
        _errorMessage = failure.message;
        if (failure is EligibilityFailure) {
          _nextEligibleDate = failure.nextEligibleDate;
          _daysUntilEligible = failure.daysRemaining;
        }
      },
      (createdRequest) {
        _state = RequestState.success;
        _currentRequest = createdRequest;
        resetForm();
      },
    );

    notifyListeners();
  }

  /// Get all open requests (for donors)
  Future<void> fetchOpenRequests() async {
    _state = RequestState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getOpenRequests();

    result.fold(
      (failure) {
        _state = RequestState.error;
        _errorMessage = failure.message;
      },
      (requests) {
        _state = RequestState.success;
        _openRequests = requests;
      },
    );

    notifyListeners();
  }

  /// Get requests for a specific recipient
  Future<void> fetchUserRequests(String recipientId) async {
    _state = RequestState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getRequestsByRecipient(recipientId);

    result.fold(
      (failure) {
        _state = RequestState.error;
        _errorMessage = failure.message;
      },
      (requests) {
        _state = RequestState.success;
        _userRequests = requests;
      },
    );

    notifyListeners();
  }

  /// Update request status (e.g., when donor matches)
  Future<void> updateRequestStatus(
    String requestId,
    RequestStatus newStatus, {
    String? donorId,
  }) async {
    final result = await _repository.updateRequestStatus(
      requestId,
      newStatus,
      donorId: donorId,
    );

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (updatedRequest) {
        _currentRequest = updatedRequest;
        // Remove from open requests list if matched
        if (newStatus == RequestStatus.matched) {
          _openRequests = _openRequests
              .where((r) => r.id != requestId)
              .toList();
        }
      },
    );

    notifyListeners();
  }

  /// Clear error state
  void clearError() {
    _errorMessage = null;
    _state = RequestState.initial;
    notifyListeners();
  }

  /// Get donations made by a donor
  Future<void> fetchDonorDonations(String donorId) async {
    _state = RequestState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getRequestsByDonor(donorId);

    result.fold(
      (failure) {
        _state = RequestState.error;
        _errorMessage = failure.message;
      },
      (requests) {
        _state = RequestState.success;
        _donorDonations = requests;
      },
    );

    notifyListeners();
  }
}
