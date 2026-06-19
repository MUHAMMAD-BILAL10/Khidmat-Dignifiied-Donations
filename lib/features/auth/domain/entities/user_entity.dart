import 'package:flutter/foundation.dart';

/// User roles in the Khidmat app
enum UserRole { donor, recipient, admin }

/// Core User entity for the domain layer
@immutable
class UserEntity {
  final String id;
  final String email;
  final String displayName;
  final UserRole role;
  final String cnic; // Pakistani National ID (13 digits)
  final String? phone;
  final String? bloodType; // A+, A-, B+, B-, AB+, AB-, O+, O-
  final bool isVerified;
  final DateTime? lastAidReceivedDate;
  final String? deviceId;
  final int anonymousId; // For display as "Donor #829" or "Recipient #102"
  final DateTime createdAt;
  final bool isFlagged;
  // Zakat eligibility, set by admin after reviewing the recipient's
  // application. `zakatApplicationStatus` is one of: null (never applied),
  // 'pending', 'approved', 'rejected'.
  final bool zakatEligible;
  final String? zakatApplicationStatus;

  const UserEntity({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.cnic,
    this.phone,
    this.bloodType,
    this.isVerified = false,
    this.lastAidReceivedDate,
    this.deviceId,
    required this.anonymousId,
    required this.createdAt,
    this.isFlagged = false,
    this.zakatEligible = false,
    this.zakatApplicationStatus,
  });

  /// Get the anonymous display name
  String get anonymousDisplayName {
    final prefix = role == UserRole.donor ? 'Donor' : 'Recipient';
    return '$prefix #$anonymousId';
  }

  /// Check if the user can receive aid based on the 4-month rule
  bool get canReceiveAid {
    if (role != UserRole.recipient) return false;
    if (lastAidReceivedDate == null) return true;

    final now = DateTime.now();
    final monthsSinceLastAid = _monthsBetween(lastAidReceivedDate!, now);
    return monthsSinceLastAid >= 4;
  }

  /// Calculate the next eligible date for aid
  DateTime? get nextEligibleDate {
    if (lastAidReceivedDate == null) return null;
    return DateTime(
      lastAidReceivedDate!.year,
      lastAidReceivedDate!.month + 4,
      lastAidReceivedDate!.day,
    );
  }

  /// Calculate months between two dates
  int _monthsBetween(DateTime from, DateTime to) {
    return (to.year - from.year) * 12 + (to.month - from.month);
  }

  UserEntity copyWith({
    String? id,
    String? email,
    String? displayName,
    UserRole? role,
    String? cnic,
    String? phone,
    String? bloodType,
    bool? isVerified,
    DateTime? lastAidReceivedDate,
    String? deviceId,
    int? anonymousId,
    DateTime? createdAt,
    bool? isFlagged,
    bool? zakatEligible,
    String? zakatApplicationStatus,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      cnic: cnic ?? this.cnic,
      phone: phone ?? this.phone,
      bloodType: bloodType ?? this.bloodType,
      isVerified: isVerified ?? this.isVerified,
      lastAidReceivedDate: lastAidReceivedDate ?? this.lastAidReceivedDate,
      deviceId: deviceId ?? this.deviceId,
      anonymousId: anonymousId ?? this.anonymousId,
      createdAt: createdAt ?? this.createdAt,
      isFlagged: isFlagged ?? this.isFlagged,
      zakatEligible: zakatEligible ?? this.zakatEligible,
      zakatApplicationStatus:
          zakatApplicationStatus ?? this.zakatApplicationStatus,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserEntity && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
