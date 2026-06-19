import 'package:flutter/foundation.dart';

@immutable
class BloodBankEntity {
  final String id;
  final String name;
  final String city;
  final String address;
  final String phone;
  final String? website;
  final Map<String, int> availableUnits;
  final bool isVerified;
  final String operatingHours;
  final DateTime lastUpdated;

  const BloodBankEntity({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.phone,
    required this.lastUpdated,
    this.website,
    this.availableUnits = const {},
    this.isVerified = false,
    this.operatingHours = '24/7',
  });

  int unitsFor(String bloodType) => availableUnits[bloodType] ?? 0;
  bool hasStock(String bloodType) => unitsFor(bloodType) > 0;
  int get totalUnits => availableUnits.values.fold(0, (a, b) => a + b);

  BloodBankEntity copyWith({
    String? id,
    String? name,
    String? city,
    String? address,
    String? phone,
    String? website,
    Map<String, int>? availableUnits,
    bool? isVerified,
    String? operatingHours,
    DateTime? lastUpdated,
  }) {
    return BloodBankEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      availableUnits: availableUnits ?? this.availableUnits,
      isVerified: isVerified ?? this.isVerified,
      operatingHours: operatingHours ?? this.operatingHours,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BloodBankEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
