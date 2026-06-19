import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/request_entity.dart';

/// Request model for Firestore serialization
/// Extends RequestEntity with JSON/Firestore conversion methods
class RequestModel extends RequestEntity {
  const RequestModel({
    required super.id,
    required super.recipientId,
    required super.category,
    required super.title,
    required super.description,
    super.status,
    super.symbolicPriceToken,
    super.urgencyLevel,
    super.proofImageUrls,
    required super.createdAt,
    required super.expiresAt,
    super.matchedDonorId,
    super.matchedAt,
    super.completedAt,
    super.isSpecialCase,
    super.isZakatEligible,
    super.bloodTypeRequired,
    super.bloodUnitsRequired,
    super.latitude,
    super.longitude,
    super.flagReason,
  });

  /// Create a RequestModel from a Firestore document
  factory RequestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return RequestModel(
      id: doc.id,
      recipientId: data['recipientId'] as String,
      category: RequestCategory.values.firstWhere(
        (c) => c.name == data['category'],
        orElse: () => RequestCategory.money,
      ),
      title: data['title'] as String,
      description: data['description'] as String,
      status: RequestStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => RequestStatus.open,
      ),
      symbolicPriceToken:
          (data['symbolicPriceToken'] as num?)?.toDouble() ??
          AppConstants.kSymbolicTokenPrice,
      urgencyLevel: UrgencyLevel.values.firstWhere(
        (u) => u.name == data['urgencyLevel'],
        orElse: () => UrgencyLevel.normal,
      ),
      proofImageUrls: List<String>.from(data['proofImageUrls'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
      matchedDonorId: data['matchedDonorId'] as String?,
      matchedAt: data['matchedAt'] != null
          ? (data['matchedAt'] as Timestamp).toDate()
          : null,
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      isSpecialCase: data['isSpecialCase'] as bool? ?? false,
      isZakatEligible: data['isZakatEligible'] as bool? ?? false,
      bloodTypeRequired: data['bloodTypeRequired'] as String?,
      bloodUnitsRequired: data['bloodUnitsRequired'] as int?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      flagReason: data['flagReason'] as String?,
    );
  }

  /// Convert to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'recipientId': recipientId,
      'category': category.name,
      'title': title,
      'description': description,
      'status': status.name,
      'symbolicPriceToken': symbolicPriceToken,
      'urgencyLevel': urgencyLevel.name,
      'proofImageUrls': proofImageUrls,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(
        DateTime.now().add(
          const Duration(days: AppConstants.kRequestExpiryDays),
        ),
      ),
      'matchedDonorId': matchedDonorId,
      'matchedAt': matchedAt != null ? Timestamp.fromDate(matchedAt!) : null,
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
      'isSpecialCase': isSpecialCase,
      'isZakatEligible': isZakatEligible,
      'bloodTypeRequired': bloodTypeRequired,
      'bloodUnitsRequired': bloodUnitsRequired,
      'latitude': latitude,
      'longitude': longitude,
      'flagReason': flagReason,
    };
  }

  /// Create a RequestModel from a RequestEntity
  factory RequestModel.fromEntity(RequestEntity entity) {
    return RequestModel(
      id: entity.id,
      recipientId: entity.recipientId,
      category: entity.category,
      title: entity.title,
      description: entity.description,
      status: entity.status,
      symbolicPriceToken: entity.symbolicPriceToken,
      urgencyLevel: entity.urgencyLevel,
      proofImageUrls: entity.proofImageUrls,
      createdAt: entity.createdAt,
      expiresAt: entity.expiresAt,
      matchedDonorId: entity.matchedDonorId,
      matchedAt: entity.matchedAt,
      completedAt: entity.completedAt,
      isSpecialCase: entity.isSpecialCase,
      isZakatEligible: entity.isZakatEligible,
      bloodTypeRequired: entity.bloodTypeRequired,
      bloodUnitsRequired: entity.bloodUnitsRequired,
      latitude: entity.latitude,
      longitude: entity.longitude,
      flagReason: entity.flagReason,
    );
  }

  /// CRITICAL LOGIC: Check if user is eligible for aid based on the 4-month rule.
  ///
  /// Wedding and Funeral categories bypass the cooldown entirely
  /// (proposal-defined exceptions).
  ///
  /// Returns true if:
  /// - category is a cooldown-exempt category (wedding/funeral)
  /// - lastAidDate is null (never received aid before)
  /// - More than 4 months have passed since lastAidDate
  static bool isEligibleForAid(
    DateTime? lastAidDate, {
    RequestCategory? category,
  }) {
    if (category != null && category.bypassesCooldown) {
      return true;
    }

    if (lastAidDate == null) {
      return true;
    }

    final now = DateTime.now();

    // Calculate the date 4 months after last aid
    final eligibleDate = DateTime(
      lastAidDate.year,
      lastAidDate.month + AppConstants.kAidCooldownMonths,
      lastAidDate.day,
    );

    // User is eligible if current date is after or on the eligible date
    return now.isAfter(eligibleDate) || now.isAtSameMomentAs(eligibleDate);
  }

  /// Calculate the next eligible date for a user
  static DateTime? getNextEligibleDate(DateTime? lastAidDate) {
    if (lastAidDate == null) {
      return null; // Already eligible
    }

    return DateTime(
      lastAidDate.year,
      lastAidDate.month + AppConstants.kAidCooldownMonths,
      lastAidDate.day,
    );
  }

  /// Get remaining days until eligible
  static int getDaysUntilEligible(DateTime? lastAidDate) {
    if (lastAidDate == null) {
      return 0;
    }

    final nextEligible = getNextEligibleDate(lastAidDate);
    if (nextEligible == null) return 0;

    final difference = nextEligible.difference(DateTime.now());
    return difference.inDays > 0 ? difference.inDays : 0;
  }
}
