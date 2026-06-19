import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/blood_donor_model.dart';
import '../models/blood_bank_model.dart';

abstract class BloodBankRemoteDataSource {
  Future<BloodDonorModel> registerAsDonor(BloodDonorModel donor);
  Future<BloodDonorModel> updateDonorAvailability(
      String donorId, bool isAvailable);
  Future<List<BloodDonorModel>> getDonors({String? bloodType, String? city});
  Future<BloodDonorModel?> getDonorByUserId(String userId);
  Future<List<BloodBankModel>> getBloodBanks({String? city});
  Future<void> recordDonation(String donorId);
}

class BloodBankRemoteDataSourceImpl implements BloodBankRemoteDataSource {
  final FirebaseFirestore _firestore;

  BloodBankRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<BloodDonorModel> registerAsDonor(BloodDonorModel donor) async {
    final docRef =
        await _firestore.collection('blood_donors').add(donor.toFirestore());
    final doc = await docRef.get();
    return BloodDonorModel.fromFirestore(doc);
  }

  @override
  Future<BloodDonorModel> updateDonorAvailability(
      String donorId, bool isAvailable) async {
    await _firestore
        .collection('blood_donors')
        .doc(donorId)
        .update({'isAvailable': isAvailable});
    final doc =
        await _firestore.collection('blood_donors').doc(donorId).get();
    return BloodDonorModel.fromFirestore(doc);
  }

  @override
  Future<List<BloodDonorModel>> getDonors(
      {String? bloodType, String? city}) async {
    // Fetch all available donors; apply optional client-side filters to avoid
    // composite index requirements during development.
    final snapshot = await _firestore
        .collection('blood_donors')
        .where('isAvailable', isEqualTo: true)
        .get();
    var results =
        snapshot.docs.map((d) => BloodDonorModel.fromFirestore(d)).toList();
    if (bloodType != null) {
      results = results.where((d) => d.bloodType == bloodType).toList();
    }
    if (city != null) {
      results = results.where((d) => d.city == city).toList();
    }
    return results;
  }

  @override
  Future<BloodDonorModel?> getDonorByUserId(String userId) async {
    final snapshot = await _firestore
        .collection('blood_donors')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return BloodDonorModel.fromFirestore(snapshot.docs.first);
  }

  @override
  Future<List<BloodBankModel>> getBloodBanks({String? city}) async {
    final snapshot = await _firestore.collection('blood_banks').get();
    if (snapshot.docs.isEmpty) return _staticFallback(city);
    var results =
        snapshot.docs.map((d) => BloodBankModel.fromFirestore(d)).toList();
    if (city != null) {
      results = results.where((b) => b.city == city).toList();
    }
    return results;
  }

  @override
  Future<void> recordDonation(String donorId) async {
    await _firestore.collection('blood_donors').doc(donorId).update({
      'lastDonationDate': FieldValue.serverTimestamp(),
      'donationCount': FieldValue.increment(1),
    });
  }

  // Static seed data shown when the blood_banks Firestore collection is empty.
  List<BloodBankModel> _staticFallback(String? city) {
    final all = <BloodBankModel>[
      BloodBankModel(
        id: 'edhi-karachi',
        name: 'Edhi Foundation Blood Bank',
        city: 'Karachi',
        address: 'Edhi Village, Korangi Road, Karachi',
        phone: '021-111-334-455',
        isVerified: true,
        availableUnits: {
          'A+': 12, 'A-': 3, 'B+': 15, 'B-': 2,
          'AB+': 4, 'AB-': 1, 'O+': 18, 'O-': 5,
        },
        operatingHours: '24/7',
        lastUpdated: DateTime.now(),
      ),
      BloodBankModel(
        id: 'indus-karachi',
        name: 'Indus Hospital Blood Bank',
        city: 'Karachi',
        address: 'Korangi Crossing, Karachi',
        phone: '021-35110000',
        isVerified: true,
        availableUnits: {
          'A+': 8, 'A-': 2, 'B+': 10, 'B-': 1,
          'AB+': 3, 'AB-': 0, 'O+': 14, 'O-': 3,
        },
        operatingHours: '24/7',
        lastUpdated: DateTime.now(),
      ),
      BloodBankModel(
        id: 'akuh-karachi',
        name: 'Aga Khan Hospital Blood Bank',
        city: 'Karachi',
        address: 'Stadium Road, Karachi',
        phone: '021-34930051',
        isVerified: true,
        availableUnits: {
          'A+': 20, 'A-': 5, 'B+': 18, 'B-': 3,
          'AB+': 6, 'AB-': 2, 'O+': 25, 'O-': 7,
        },
        operatingHours: '24/7',
        lastUpdated: DateTime.now(),
      ),
      BloodBankModel(
        id: 'siut-karachi',
        name: 'SIUT Blood Bank',
        city: 'Karachi',
        address: 'Dow University of Health Sciences, Karachi',
        phone: '021-99215740',
        isVerified: true,
        availableUnits: {
          'A+': 6, 'A-': 1, 'B+': 8, 'B-': 2,
          'AB+': 2, 'AB-': 0, 'O+': 10, 'O-': 2,
        },
        operatingHours: '8am – 10pm',
        lastUpdated: DateTime.now(),
      ),
      BloodBankModel(
        id: 'prc-lahore',
        name: 'Pakistan Red Crescent Blood Bank',
        city: 'Lahore',
        address: 'Abbot Road, Lahore',
        phone: '042-36280526',
        isVerified: true,
        availableUnits: {
          'A+': 15, 'A-': 4, 'B+': 20, 'B-': 3,
          'AB+': 5, 'AB-': 1, 'O+': 22, 'O-': 6,
        },
        operatingHours: '24/7',
        lastUpdated: DateTime.now(),
      ),
      BloodBankModel(
        id: 'shaukat-lahore',
        name: 'Shaukat Khanum Blood Bank',
        city: 'Lahore',
        address: 'M.A. Johar Town, Lahore',
        phone: '042-35945100',
        isVerified: true,
        availableUnits: {
          'A+': 10, 'A-': 3, 'B+': 12, 'B-': 2,
          'AB+': 4, 'AB-': 1, 'O+': 16, 'O-': 4,
        },
        operatingHours: '24/7',
        lastUpdated: DateTime.now(),
      ),
      BloodBankModel(
        id: 'services-lahore',
        name: 'Services Hospital Blood Bank',
        city: 'Lahore',
        address: 'Ghaus-ul-Azam Avenue, Lahore',
        phone: '042-99203420',
        isVerified: true,
        availableUnits: {
          'A+': 9, 'A-': 2, 'B+': 11, 'B-': 1,
          'AB+': 3, 'AB-': 0, 'O+': 14, 'O-': 3,
        },
        operatingHours: '24/7',
        lastUpdated: DateTime.now(),
      ),
      BloodBankModel(
        id: 'pims-islamabad',
        name: 'PIMS Blood Bank',
        city: 'Islamabad',
        address: 'G-8/1, Islamabad',
        phone: '051-9261170',
        isVerified: true,
        availableUnits: {
          'A+': 14, 'A-': 3, 'B+': 16, 'B-': 2,
          'AB+': 5, 'AB-': 1, 'O+': 20, 'O-': 5,
        },
        operatingHours: '24/7',
        lastUpdated: DateTime.now(),
      ),
      BloodBankModel(
        id: 'shifa-islamabad',
        name: 'Shifa International Hospital Blood Bank',
        city: 'Islamabad',
        address: 'H-8/4, Islamabad',
        phone: '051-8463000',
        isVerified: true,
        availableUnits: {
          'A+': 11, 'A-': 3, 'B+': 13, 'B-': 2,
          'AB+': 4, 'AB-': 1, 'O+': 17, 'O-': 4,
        },
        operatingHours: '24/7',
        lastUpdated: DateTime.now(),
      ),
      BloodBankModel(
        id: 'hmc-peshawar',
        name: 'Hayatabad Medical Complex Blood Bank',
        city: 'Peshawar',
        address: 'Hayatabad, Peshawar',
        phone: '091-9217402',
        isVerified: true,
        availableUnits: {
          'A+': 7, 'A-': 1, 'B+': 9, 'B-': 1,
          'AB+': 2, 'AB-': 0, 'O+': 11, 'O-': 2,
        },
        operatingHours: '24/7',
        lastUpdated: DateTime.now(),
      ),
    ];
    if (city == null) return all;
    return all.where((b) => b.city == city).toList();
  }
}
