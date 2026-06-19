import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/blood_donor_entity.dart';

class BloodDonorModel extends BloodDonorEntity {
  const BloodDonorModel({
    required super.id,
    required super.userId,
    required super.bloodType,
    required super.city,
    required super.anonymousId,
    required super.registeredAt,
    super.contactPhone,
    super.isAvailable,
    super.lastDonationDate,
    super.donationCount,
  });

  factory BloodDonorModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BloodDonorModel(
      id: doc.id,
      userId: data['userId'] as String,
      bloodType: data['bloodType'] as String,
      city: data['city'] as String,
      anonymousId: data['anonymousId'] as int? ?? 1000,
      contactPhone: data['contactPhone'] as String?,
      isAvailable: data['isAvailable'] as bool? ?? true,
      lastDonationDate: data['lastDonationDate'] != null
          ? (data['lastDonationDate'] as Timestamp).toDate()
          : null,
      donationCount: data['donationCount'] as int? ?? 0,
      registeredAt: data['registeredAt'] != null
          ? (data['registeredAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'bloodType': bloodType,
      'city': city,
      'anonymousId': anonymousId,
      'contactPhone': contactPhone,
      'isAvailable': isAvailable,
      'lastDonationDate': lastDonationDate != null
          ? Timestamp.fromDate(lastDonationDate!)
          : null,
      'donationCount': donationCount,
      'registeredAt': FieldValue.serverTimestamp(),
    };
  }

  static BloodDonorModel fromEntity(BloodDonorEntity entity) {
    return BloodDonorModel(
      id: entity.id,
      userId: entity.userId,
      bloodType: entity.bloodType,
      city: entity.city,
      anonymousId: entity.anonymousId,
      contactPhone: entity.contactPhone,
      isAvailable: entity.isAvailable,
      lastDonationDate: entity.lastDonationDate,
      donationCount: entity.donationCount,
      registeredAt: entity.registeredAt,
    );
  }
}
