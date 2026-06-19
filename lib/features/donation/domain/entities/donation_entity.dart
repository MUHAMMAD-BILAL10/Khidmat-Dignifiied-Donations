import 'package:flutter/foundation.dart';

/// Islamic donation type classification
enum DonationType {
  general('General Donation', 'A general charitable gift'),
  zakat('Zakat', 'Obligatory annual purification of wealth'),
  sadqa('Sadqa', 'Voluntary charity for Allah\'s pleasure'),
  kaffarah('Kaffarah', 'Expiation for a broken oath or fast'),
  lillah('Lillah', 'For the sake of Allah — general charity');

  final String displayName;
  final String description;

  const DonationType(this.displayName, this.description);
}

/// Payment methods available in Pakistan
enum PaymentMethod {
  bankTransfer('Bank Transfer', 'Direct bank transfer via IBAN'),
  jazzcash('JazzCash', 'Mobile money by Jazz'),
  easypaisa('Easypaisa', 'Mobile money by Telenor'),
  card('Card', 'Credit/Debit Card');

  final String displayName;
  final String description;

  const PaymentMethod(this.displayName, this.description);
}

/// Payment/Donation status
enum PaymentStatus {
  pending('Pending', 'Awaiting transfer'),
  transferred('Transferred', 'Donor claims transfer made'),
  verified('Verified', 'Admin verified the transfer'),
  completed('Completed', 'Funds disbursed to recipient'),
  failed('Failed', 'Transfer verification failed'),
  refunded('Refunded', 'Payment refunded');

  final String displayName;
  final String description;

  const PaymentStatus(this.displayName, this.description);
}

/// Donation entity for the domain layer
@immutable
class DonationEntity {
  final String id;
  final String requestId;
  final String donorId;
  final String recipientId;
  final double amount;
  final PaymentMethod method;
  final PaymentStatus status;
  final String? transactionReference; // Donor's bank reference
  final String? proofImageUrl; // Screenshot of transfer
  final DateTime createdAt;
  final DateTime? transferredAt;
  final DateTime? verifiedAt;
  final DateTime? completedAt;
  final String? verifiedByAdminId;
  final String? notes;
  final DonationType donationType;

  const DonationEntity({
    required this.id,
    required this.requestId,
    required this.donorId,
    required this.recipientId,
    required this.amount,
    required this.method,
    this.status = PaymentStatus.pending,
    this.transactionReference,
    this.proofImageUrl,
    required this.createdAt,
    this.transferredAt,
    this.verifiedAt,
    this.completedAt,
    this.verifiedByAdminId,
    this.notes,
    this.donationType = DonationType.general,
  });

  DonationEntity copyWith({
    String? id,
    String? requestId,
    String? donorId,
    String? recipientId,
    double? amount,
    PaymentMethod? method,
    PaymentStatus? status,
    String? transactionReference,
    String? proofImageUrl,
    DateTime? createdAt,
    DateTime? transferredAt,
    DateTime? verifiedAt,
    DateTime? completedAt,
    String? verifiedByAdminId,
    String? notes,
    DonationType? donationType,
  }) {
    return DonationEntity(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      donorId: donorId ?? this.donorId,
      recipientId: recipientId ?? this.recipientId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      status: status ?? this.status,
      transactionReference: transactionReference ?? this.transactionReference,
      proofImageUrl: proofImageUrl ?? this.proofImageUrl,
      createdAt: createdAt ?? this.createdAt,
      transferredAt: transferredAt ?? this.transferredAt,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      completedAt: completedAt ?? this.completedAt,
      verifiedByAdminId: verifiedByAdminId ?? this.verifiedByAdminId,
      notes: notes ?? this.notes,
      donationType: donationType ?? this.donationType,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestId': requestId,
      'donorId': donorId,
      'recipientId': recipientId,
      'amount': amount,
      'method': method.name,
      'status': status.name,
      'transactionReference': transactionReference,
      'proofImageUrl': proofImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'transferredAt': transferredAt?.toIso8601String(),
      'verifiedAt': verifiedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'verifiedByAdminId': verifiedByAdminId,
      'notes': notes,
      'donationType': donationType.name,
    };
  }

  factory DonationEntity.fromJson(Map<String, dynamic> json) {
    return DonationEntity(
      id: json['id'] as String,
      requestId: json['requestId'] as String,
      donorId: json['donorId'] as String,
      recipientId: json['recipientId'] as String,
      amount: (json['amount'] as num).toDouble(),
      method: PaymentMethod.values.firstWhere(
        (e) => e.name == json['method'],
        orElse: () => PaymentMethod.bankTransfer,
      ),
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PaymentStatus.pending,
      ),
      transactionReference: json['transactionReference'] as String?,
      proofImageUrl: json['proofImageUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      transferredAt: json['transferredAt'] != null
          ? DateTime.parse(json['transferredAt'] as String)
          : null,
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.parse(json['verifiedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      verifiedByAdminId: json['verifiedByAdminId'] as String?,
      notes: json['notes'] as String?,
      donationType: DonationType.values.firstWhere(
        (e) => e.name == json['donationType'],
        orElse: () => DonationType.general,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DonationEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Bank account details for receiving donations
class BankAccountDetails {
  final String bankName;
  final String accountTitle;
  final String accountNumber;
  final String iban;
  final String branchCode;
  final String? swiftCode;

  const BankAccountDetails({
    required this.bankName,
    required this.accountTitle,
    required this.accountNumber,
    required this.iban,
    required this.branchCode,
    this.swiftCode,
  });

  /// Default organization bank account
  /// TODO: Move to Firebase Remote Config
  static const BankAccountDetails khidmatAccount = BankAccountDetails(
    bankName: 'Meezan Bank',
    accountTitle: 'Khidmat Donations',
    accountNumber: '0123456789012',
    iban: 'PK36MEZN0099012345678901',
    branchCode: '0099',
  );

  /// Format IBAN with spaces for readability
  String get formattedIban {
    final iban = this.iban.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < iban.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(iban[i]);
    }
    return buffer.toString();
  }
}
