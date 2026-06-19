import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';

import '../../domain/entities/donation_entity.dart';

/// Remote data source for donation operations
abstract class DonationRemoteDataSource {
  /// Create a new donation record
  Future<DonationEntity> createDonation(DonationEntity donation);

  /// Update donation status (after transfer proof upload)
  Future<void> updateDonation(DonationEntity donation);

  /// Upload transfer proof image
  Future<String> uploadTransferProof(String donationId, Uint8List imageData);

  /// Get donations by donor ID
  Future<List<DonationEntity>> getDonationsByDonor(String donorId);

  /// Get donations for a specific request
  Future<List<DonationEntity>> getDonationsForRequest(String requestId);

  /// Get pending donations for admin verification
  Future<List<DonationEntity>> getPendingDonations();

  /// Admin: Verify a donation
  Future<void> verifyDonation(
    String donationId,
    String adminId,
    bool approved,
    String? notes,
  );
}

/// Implementation of donation remote data source
class DonationRemoteDataSourceImpl implements DonationRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  DonationRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _donationsRef =>
      _firestore.collection('donations');

  @override
  Future<DonationEntity> createDonation(DonationEntity donation) async {
    final docRef = _donationsRef.doc();
    final donationWithId = donation.copyWith(id: docRef.id);
    await docRef.set(donationWithId.toJson());
    return donationWithId;
  }

  @override
  Future<void> updateDonation(DonationEntity donation) async {
    await _donationsRef.doc(donation.id).update(donation.toJson());
  }

  @override
  Future<String> uploadTransferProof(
    String donationId,
    Uint8List imageData,
  ) async {
    final ref = _storage.ref().child('donation_proofs/$donationId.jpg');

    await ref.putData(imageData, SettableMetadata(contentType: 'image/jpeg'));

    return await ref.getDownloadURL();
  }

  @override
  Future<List<DonationEntity>> getDonationsByDonor(String donorId) async {
    final snapshot = await _donationsRef
        .where('donorId', isEqualTo: donorId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => DonationEntity.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<List<DonationEntity>> getDonationsForRequest(String requestId) async {
    final snapshot = await _donationsRef
        .where('requestId', isEqualTo: requestId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => DonationEntity.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<List<DonationEntity>> getPendingDonations() async {
    final snapshot = await _donationsRef
        .where('status', isEqualTo: PaymentStatus.transferred.name)
        .orderBy('transferredAt', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => DonationEntity.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<void> verifyDonation(
    String donationId,
    String adminId,
    bool approved,
    String? notes,
  ) async {
    final now = DateTime.now();

    await _donationsRef.doc(donationId).update({
      'status': approved
          ? PaymentStatus.verified.name
          : PaymentStatus.failed.name,
      'verifiedAt': now.toIso8601String(),
      'verifiedByAdminId': adminId,
      if (notes != null) 'notes': notes,
    });

    // If approved, also update the related request
    if (approved) {
      final donationDoc = await _donationsRef.doc(donationId).get();
      final donation = DonationEntity.fromJson(donationDoc.data()!);

      await _firestore.collection('requests').doc(donation.requestId).update({
        'status': 'completed',
        'completedAt': now.toIso8601String(),
        'donationId': donationId,
        'donationAmount': donation.amount,
      });
    }
  }
}
