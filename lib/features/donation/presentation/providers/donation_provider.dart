import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

import '../../domain/entities/donation_entity.dart';
import '../../data/datasources/donation_remote_datasource.dart';

/// Provider for donation state management
class DonationProvider extends ChangeNotifier {
  final DonationRemoteDataSource _dataSource;

  DonationProvider({DonationRemoteDataSource? dataSource})
    : _dataSource = dataSource ?? DonationRemoteDataSourceImpl();

  // State
  bool _isLoading = false;
  String? _errorMessage;
  List<DonationEntity> _myDonations = [];
  List<DonationEntity> _pendingDonations = [];
  DonationEntity? _currentDonation;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<DonationEntity> get myDonations => _myDonations;
  List<DonationEntity> get pendingDonations => _pendingDonations;
  DonationEntity? get currentDonation => _currentDonation;

  /// Create a new donation (before bank transfer)
  Future<DonationEntity?> createDonation({
    required String requestId,
    required String donorId,
    required String recipientId,
    required double amount,
    DonationType donationType = DonationType.general,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final donation = DonationEntity(
        id: '', // Will be set by Firestore
        requestId: requestId,
        donorId: donorId,
        recipientId: recipientId,
        amount: amount,
        method: PaymentMethod.bankTransfer,
        status: PaymentStatus.pending,
        createdAt: DateTime.now(),
        donationType: donationType,
      );

      _currentDonation = await _dataSource.createDonation(donation);
      _isLoading = false;
      notifyListeners();
      return _currentDonation;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Mark donation as transferred and upload proof
  Future<bool> submitTransferProof({
    required String donationId,
    required String transactionReference,
    required XFile imageFile,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Read image as bytes (works on both web and mobile)
      final Uint8List imageData = await imageFile.readAsBytes();

      final imageUrl = await _dataSource.uploadTransferProof(
        donationId,
        imageData,
      );

      // Update donation status
      final updatedDonation = _currentDonation!.copyWith(
        status: PaymentStatus.transferred,
        transactionReference: transactionReference,
        proofImageUrl: imageUrl,
        transferredAt: DateTime.now(),
      );

      await _dataSource.updateDonation(updatedDonation);
      _currentDonation = updatedDonation;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Fetch donations made by current user
  Future<void> fetchMyDonations(String donorId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _myDonations = await _dataSource.getDonationsByDonor(donorId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Admin: Fetch pending donations for verification
  Future<void> fetchPendingDonations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pendingDonations = await _dataSource.getPendingDonations();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Admin: Verify or reject a donation
  Future<bool> verifyDonation({
    required String donationId,
    required String adminId,
    required bool approved,
    String? notes,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _dataSource.verifyDonation(donationId, adminId, approved, notes);

      // Remove from pending list
      _pendingDonations.removeWhere((d) => d.id == donationId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear current donation
  void clearCurrentDonation() {
    _currentDonation = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
