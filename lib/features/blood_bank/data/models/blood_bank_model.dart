import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/blood_bank_entity.dart';

class BloodBankModel extends BloodBankEntity {
  const BloodBankModel({
    required super.id,
    required super.name,
    required super.city,
    required super.address,
    required super.phone,
    required super.lastUpdated,
    super.website,
    super.availableUnits,
    super.isVerified,
    super.operatingHours,
  });

  factory BloodBankModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final rawUnits = data['availableUnits'] as Map<String, dynamic>? ?? {};
    final units = rawUnits.map((k, v) => MapEntry(k, (v as num).toInt()));
    return BloodBankModel(
      id: doc.id,
      name: data['name'] as String,
      city: data['city'] as String,
      address: data['address'] as String,
      phone: data['phone'] as String,
      website: data['website'] as String?,
      availableUnits: units,
      isVerified: data['isVerified'] as bool? ?? false,
      operatingHours: data['operatingHours'] as String? ?? '24/7',
      lastUpdated: data['lastUpdated'] != null
          ? (data['lastUpdated'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'city': city,
      'address': address,
      'phone': phone,
      'website': website,
      'availableUnits': availableUnits,
      'isVerified': isVerified,
      'operatingHours': operatingHours,
      'lastUpdated': FieldValue.serverTimestamp(),
    };
  }
}
