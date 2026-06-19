import 'package:flutter/foundation.dart';

/// Current precious metal rates in PKR (approximate, update periodically)
class ZakatRates {
  static const double silverPricePerGram = 260.0; // PKR per gram
  static const double goldPricePerGram = 18500.0; // PKR per gram

  /// Nisab threshold using silver standard (612.36g of silver)
  /// Silver standard is used as it benefits more people in need
  static const double nisabSilverGrams = 612.36;

  static double get nisabPKR => nisabSilverGrams * silverPricePerGram;

  /// Zakat rate: 2.5% of net zakatable wealth
  static const double zakatRate = 0.025;

  static const String lastUpdated = 'April 2025';
}

/// Holds user-entered asset and liability data for Zakat calculation
@immutable
class ZakatInputEntity {
  final double cashAndBank;
  final double goldGrams;
  final double silverGrams;
  final double businessInventory;
  final double investments;
  final double receivables;
  final double totalDebts;

  const ZakatInputEntity({
    this.cashAndBank = 0,
    this.goldGrams = 0,
    this.silverGrams = 0,
    this.businessInventory = 0,
    this.investments = 0,
    this.receivables = 0,
    this.totalDebts = 0,
  });

  ZakatInputEntity copyWith({
    double? cashAndBank,
    double? goldGrams,
    double? silverGrams,
    double? businessInventory,
    double? investments,
    double? receivables,
    double? totalDebts,
  }) {
    return ZakatInputEntity(
      cashAndBank: cashAndBank ?? this.cashAndBank,
      goldGrams: goldGrams ?? this.goldGrams,
      silverGrams: silverGrams ?? this.silverGrams,
      businessInventory: businessInventory ?? this.businessInventory,
      investments: investments ?? this.investments,
      receivables: receivables ?? this.receivables,
      totalDebts: totalDebts ?? this.totalDebts,
    );
  }
}

/// Result of a Zakat calculation
@immutable
class ZakatResultEntity {
  final double totalAssets;
  final double goldValuePKR;
  final double silverValuePKR;
  final double netZakatableWealth;
  final double nisabThreshold;
  final bool isZakatObligatory;
  final double zakatDuePKR;

  const ZakatResultEntity({
    required this.totalAssets,
    required this.goldValuePKR,
    required this.silverValuePKR,
    required this.netZakatableWealth,
    required this.nisabThreshold,
    required this.isZakatObligatory,
    required this.zakatDuePKR,
  });

  static ZakatResultEntity calculate(ZakatInputEntity input) {
    final goldValue = input.goldGrams * ZakatRates.goldPricePerGram;
    final silverValue = input.silverGrams * ZakatRates.silverPricePerGram;

    final totalAssets = input.cashAndBank +
        goldValue +
        silverValue +
        input.businessInventory +
        input.investments +
        input.receivables;

    final netWealth = totalAssets - input.totalDebts;
    final nisab = ZakatRates.nisabPKR;
    final obligatory = netWealth >= nisab;
    final zakatDue = obligatory ? netWealth * ZakatRates.zakatRate : 0.0;

    return ZakatResultEntity(
      totalAssets: totalAssets,
      goldValuePKR: goldValue,
      silverValuePKR: silverValue,
      netZakatableWealth: netWealth < 0 ? 0 : netWealth,
      nisabThreshold: nisab,
      isZakatObligatory: obligatory,
      zakatDuePKR: zakatDue,
    );
  }
}
