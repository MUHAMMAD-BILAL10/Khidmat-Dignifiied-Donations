import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../domain/entities/blood_donor_entity.dart';
import '../../domain/entities/blood_bank_entity.dart';
import '../../domain/repositories/blood_bank_repository.dart';

enum BloodBankState { initial, loading, success, error }

class BloodBankProvider extends ChangeNotifier {
  final BloodBankRepository repository;

  BloodBankProvider({required this.repository});

  BloodBankState _state = BloodBankState.initial;
  BloodBankState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  BloodDonorEntity? _myDonorProfile;
  BloodDonorEntity? get myDonorProfile => _myDonorProfile;
  bool get isRegisteredAsDonor => _myDonorProfile != null;

  List<BloodDonorEntity> _donors = [];
  List<BloodDonorEntity> get donors => _donors;

  List<BloodBankEntity> _bloodBanks = [];
  List<BloodBankEntity> get bloodBanks => _bloodBanks;

  String? _selectedBloodType;
  String? get selectedBloodType => _selectedBloodType;

  String? _selectedCity;
  String? get selectedCity => _selectedCity;

  // Registration form state
  String? _formBloodType;
  String? get formBloodType => _formBloodType;

  String _formCity = '';
  String get formCity => _formCity;

  String _formPhone = '';
  String get formPhone => _formPhone;

  bool _formSharePhone = true;
  bool get formSharePhone => _formSharePhone;

  void setFilterBloodType(String? type) {
    _selectedBloodType = type;
    notifyListeners();
    fetchDonors();
  }

  void setFilterCity(String? city) {
    _selectedCity = city;
    notifyListeners();
    fetchDonors();
    fetchBloodBanks();
  }

  void setFormBloodType(String? type) {
    _formBloodType = type;
    notifyListeners();
  }

  void setFormCity(String city) {
    _formCity = city;
    notifyListeners();
  }

  void setFormPhone(String phone) {
    _formPhone = phone;
    notifyListeners();
  }

  void setFormSharePhone(bool value) {
    _formSharePhone = value;
    notifyListeners();
  }

  Future<void> initialize(String userId) async {
    await loadMyDonorProfile(userId);
    await Future.wait([fetchDonors(), fetchBloodBanks()]);
  }

  Future<void> loadMyDonorProfile(String userId) async {
    final result = await repository.getDonorByUserId(userId);
    result.fold((_) {}, (donor) {
      _myDonorProfile = donor;
      notifyListeners();
    });
  }

  Future<void> fetchDonors() async {
    _state = BloodBankState.loading;
    notifyListeners();
    final result = await repository.getDonors(
      bloodType: _selectedBloodType,
      city: _selectedCity,
    );
    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _state = BloodBankState.error;
      },
      (donors) {
        _donors = donors;
        _state = BloodBankState.success;
      },
    );
    notifyListeners();
  }

  Future<void> fetchBloodBanks() async {
    final result = await repository.getBloodBanks(city: _selectedCity);
    result.fold(
      (_) {},
      (banks) {
        _bloodBanks = banks;
        notifyListeners();
      },
    );
  }

  Future<bool> registerAsDonor({
    required String userId,
    required String bloodType,
    required String city,
    String? contactPhone,
  }) async {
    _state = BloodBankState.loading;
    notifyListeners();

    final donor = BloodDonorEntity(
      id: '',
      userId: userId,
      bloodType: bloodType,
      city: city,
      anonymousId: 1000 + Random().nextInt(9000),
      contactPhone: contactPhone,
      registeredAt: DateTime.now(),
    );

    final result = await repository.registerAsDonor(donor);
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _state = BloodBankState.error;
        notifyListeners();
        return false;
      },
      (registered) {
        _myDonorProfile = registered;
        _state = BloodBankState.success;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> toggleMyAvailability() async {
    if (_myDonorProfile == null) return false;
    final newValue = !_myDonorProfile!.isAvailable;
    final result =
        await repository.updateDonorAvailability(_myDonorProfile!.id, newValue);
    return result.fold(
      (_) => false,
      (updated) {
        _myDonorProfile = updated;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> markDonated() async {
    if (_myDonorProfile == null) return false;
    final result = await repository.recordDonation(_myDonorProfile!.id);
    return result.fold((_) => false, (_) {
      _myDonorProfile = _myDonorProfile!.copyWith(
        lastDonationDate: DateTime.now(),
        donationCount: _myDonorProfile!.donationCount + 1,
      );
      notifyListeners();
      return true;
    });
  }

  void resetFormState() {
    _formBloodType = null;
    _formCity = '';
    _formPhone = '';
    _formSharePhone = true;
    notifyListeners();
  }
}
