import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_constants.dart';

/// Request categories available in Khidmat
enum RequestCategory {
  money('Money', 'Financial assistance for urgent needs'),
  groceries('Groceries', 'Food and daily essentials'),
  clothes('Clothes', 'Clothing and wearables'),
  household('Household', 'Household items and utilities'),
  blood('Blood', 'Emergency blood donation'),
  wedding('Wedding', 'Wedding-related aid (cooldown-exempt)'),
  funeral('Funeral', 'Funeral-related aid (cooldown-exempt)');

  final String displayName;
  final String description;

  const RequestCategory(this.displayName, this.description);

  /// Categories that bypass the 4-month cooldown rule.
  bool get bypassesCooldown =>
      this == RequestCategory.wedding || this == RequestCategory.funeral;
}

/// Request status lifecycle
enum RequestStatus {
  open('Open', 'Waiting for a donor'),
  matched('Matched', 'A donor has been found'),
  completed('Completed', 'Aid successfully delivered'),
  expired('Expired', 'Request expired after 30 days'),
  underReview('Under Review', 'Pending admin review'),
  flaggedForFraud('Flagged', 'Flagged by fraud-detection rules'),
  rejected('Rejected', 'Rejected by admin');

  final String displayName;
  final String description;

  const RequestStatus(this.displayName, this.description);
}

/// Urgency level for prioritization
enum UrgencyLevel {
  normal('Normal', 1),
  urgent('Urgent', 2),
  critical('Critical', 3);

  final String displayName;
  final int priority;

  const UrgencyLevel(this.displayName, this.priority);
}

/// Core Request entity for the domain layer
@immutable
class RequestEntity {
  final String id;
  final String recipientId;
  final RequestCategory category;
  final String title;
  final String description;
  final RequestStatus status;
  final double symbolicPriceToken;
  final UrgencyLevel urgencyLevel;
  final List<String> proofImageUrls;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? matchedDonorId;
  final DateTime? matchedAt;
  final DateTime? completedAt;
  final bool isSpecialCase; // For wedding/funeral exceptions
  final bool isZakatEligible; // Recipient declares Zakat eligibility
  // Blood donation specific fields
  final String? bloodTypeRequired; // A+, A-, B+, B-, AB+, AB-, O+, O-
  final int? bloodUnitsRequired; // Number of units needed
  // Geo-tagging (optional — recipient opts in)
  final double? latitude;
  final double? longitude;
  // Fraud-detection: human-readable reason populated when status is
  // flaggedForFraud or underReview.
  final String? flagReason;

  const RequestEntity({
    required this.id,
    required this.recipientId,
    required this.category,
    required this.title,
    required this.description,
    this.status = RequestStatus.open,
    this.symbolicPriceToken = AppConstants.kSymbolicTokenPrice,
    this.urgencyLevel = UrgencyLevel.normal,
    this.proofImageUrls = const [],
    required this.createdAt,
    required this.expiresAt,
    this.matchedDonorId,
    this.matchedAt,
    this.completedAt,
    this.isSpecialCase = false,
    this.isZakatEligible = false,
    this.bloodTypeRequired,
    this.bloodUnitsRequired,
    this.latitude,
    this.longitude,
    this.flagReason,
  });

  /// Check if the request has expired
  bool get isExpired {
    return DateTime.now().isAfter(expiresAt) && status == RequestStatus.open;
  }

  /// Days remaining before expiry
  int get daysUntilExpiry {
    final difference = expiresAt.difference(DateTime.now());
    return difference.inDays > 0 ? difference.inDays : 0;
  }

  /// Check if request is still active (open and not expired)
  bool get isActive {
    return status == RequestStatus.open && !isExpired;
  }

  RequestEntity copyWith({
    String? id,
    String? recipientId,
    RequestCategory? category,
    String? title,
    String? description,
    RequestStatus? status,
    double? symbolicPriceToken,
    UrgencyLevel? urgencyLevel,
    List<String>? proofImageUrls,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? matchedDonorId,
    DateTime? matchedAt,
    DateTime? completedAt,
    bool? isSpecialCase,
    bool? isZakatEligible,
    String? bloodTypeRequired,
    int? bloodUnitsRequired,
    double? latitude,
    double? longitude,
    String? flagReason,
  }) {
    return RequestEntity(
      id: id ?? this.id,
      recipientId: recipientId ?? this.recipientId,
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      symbolicPriceToken: symbolicPriceToken ?? this.symbolicPriceToken,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      proofImageUrls: proofImageUrls ?? this.proofImageUrls,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      matchedDonorId: matchedDonorId ?? this.matchedDonorId,
      matchedAt: matchedAt ?? this.matchedAt,
      completedAt: completedAt ?? this.completedAt,
      isSpecialCase: isSpecialCase ?? this.isSpecialCase,
      isZakatEligible: isZakatEligible ?? this.isZakatEligible,
      bloodTypeRequired: bloodTypeRequired ?? this.bloodTypeRequired,
      bloodUnitsRequired: bloodUnitsRequired ?? this.bloodUnitsRequired,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      flagReason: flagReason ?? this.flagReason,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RequestEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
