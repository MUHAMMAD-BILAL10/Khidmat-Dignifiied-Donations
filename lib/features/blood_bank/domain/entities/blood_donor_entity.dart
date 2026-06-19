import 'package:flutter/foundation.dart';

const List<String> kBloodTypes = [
  'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-',
];

// Who each type can donate to
const Map<String, List<String>> kBloodCompatibility = {
  'O-': ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
  'O+': ['A+', 'B+', 'AB+', 'O+'],
  'A-': ['A+', 'A-', 'AB+', 'AB-'],
  'A+': ['A+', 'AB+'],
  'B-': ['B+', 'B-', 'AB+', 'AB-'],
  'B+': ['B+', 'AB+'],
  'AB-': ['AB+', 'AB-'],
  'AB+': ['AB+'],
};

const List<String> kPakistaniCities = [
  'Karachi',
  'Lahore',
  'Islamabad',
  'Rawalpindi',
  'Faisalabad',
  'Multan',
  'Peshawar',
  'Quetta',
  'Hyderabad',
  'Sialkot',
  'Gujranwala',
  'Bahawalpur',
];

@immutable
class BloodDonorEntity {
  final String id;
  final String userId;
  final String bloodType;
  final String city;
  final String? contactPhone;
  final bool isAvailable;
  final DateTime? lastDonationDate;
  final int donationCount;
  final DateTime registeredAt;
  final int anonymousId;

  const BloodDonorEntity({
    required this.id,
    required this.userId,
    required this.bloodType,
    required this.city,
    required this.anonymousId,
    required this.registeredAt,
    this.contactPhone,
    this.isAvailable = true,
    this.lastDonationDate,
    this.donationCount = 0,
  });

  // WHO guideline: 90 days between whole blood donations
  bool get canDonateNow =>
      isAvailable &&
      (lastDonationDate == null ||
          DateTime.now().difference(lastDonationDate!).inDays >= 90);

  String get displayName => 'Donor #$anonymousId';

  int get daysSinceLastDonation => lastDonationDate == null
      ? 999
      : DateTime.now().difference(lastDonationDate!).inDays;

  List<String> get compatibleWith => kBloodCompatibility[bloodType] ?? [];

  BloodDonorEntity copyWith({
    String? id,
    String? userId,
    String? bloodType,
    String? city,
    String? contactPhone,
    bool? isAvailable,
    DateTime? lastDonationDate,
    int? donationCount,
    DateTime? registeredAt,
    int? anonymousId,
  }) {
    return BloodDonorEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bloodType: bloodType ?? this.bloodType,
      city: city ?? this.city,
      contactPhone: contactPhone ?? this.contactPhone,
      isAvailable: isAvailable ?? this.isAvailable,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      donationCount: donationCount ?? this.donationCount,
      registeredAt: registeredAt ?? this.registeredAt,
      anonymousId: anonymousId ?? this.anonymousId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BloodDonorEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
