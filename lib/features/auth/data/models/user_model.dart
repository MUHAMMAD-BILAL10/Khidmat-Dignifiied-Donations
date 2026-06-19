import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../domain/entities/user_entity.dart';

/// User model with Firebase serialization
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.displayName,
    required super.role,
    required super.cnic,
    super.phone,
    super.bloodType,
    super.isVerified,
    super.lastAidReceivedDate,
    super.deviceId,
    required super.anonymousId,
    required super.createdAt,
    super.isFlagged,
    super.zakatEligible,
    super.zakatApplicationStatus,
  });

  /// Create UserModel from Firebase Auth User (used after signup with CNIC)
  factory UserModel.fromFirebaseUser(
    firebase_auth.User user, {
    UserRole? role,
    required String cnic,
  }) {
    return UserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'User',
      role: role ?? UserRole.recipient,
      cnic: cnic,
      phone: user.phoneNumber,
      isVerified: user.emailVerified,
      anonymousId: Random().nextInt(9000) + 1000, // Generate 4-digit ID
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }

  /// Create UserModel from Firestore document
  factory UserModel.fromFirestore(Map<String, dynamic> data, String id) {
    // Helper to parse DateTime from Firestore (handles both Timestamp and String)
    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value);
      // Handle Firestore Timestamp
      if (value.runtimeType.toString().contains('Timestamp')) {
        return (value as dynamic).toDate();
      }
      return null;
    }

    return UserModel(
      id: id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? 'User',
      role: UserRole.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => UserRole.recipient,
      ),
      cnic: data['cnic'] ?? '',
      phone: data['phone'],
      bloodType: data['bloodType'],
      isVerified: data['isVerified'] ?? false,
      lastAidReceivedDate: parseDateTime(data['lastAidReceivedDate']),
      deviceId: data['deviceId'],
      anonymousId: data['anonymousId'] ?? Random().nextInt(9000) + 1000,
      createdAt: parseDateTime(data['createdAt']) ?? DateTime.now(),
      isFlagged: data['isFlagged'] ?? false,
      zakatEligible: data['zakatEligible'] ?? false,
      zakatApplicationStatus: data['zakatApplicationStatus'],
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'role': role.name,
      'cnic': cnic,
      'phone': phone,
      'bloodType': bloodType,
      'isVerified': isVerified,
      'lastAidReceivedDate': lastAidReceivedDate?.toIso8601String(),
      'deviceId': deviceId,
      'anonymousId': anonymousId,
      'createdAt': createdAt.toIso8601String(),
      'isFlagged': isFlagged,
      'zakatEligible': zakatEligible,
      'zakatApplicationStatus': zakatApplicationStatus,
    };
  }

  /// Create a copy with updated fields
  @override
  UserModel copyWith({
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
    return UserModel(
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
}
