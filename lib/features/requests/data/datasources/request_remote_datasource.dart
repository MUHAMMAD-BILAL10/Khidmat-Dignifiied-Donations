import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/request_entity.dart';
import '../models/request_model.dart';

/// Remote data source for Request operations with Firebase
abstract class RequestRemoteDataSource {
  Future<RequestModel> createRequest(RequestModel request);
  Future<List<RequestModel>> getOpenRequests();
  Future<List<RequestModel>> getRequestsByRecipient(String recipientId);
  Future<RequestModel> getRequestById(String requestId);
  Future<RequestModel> updateRequestStatus(
    String requestId,
    RequestStatus newStatus, {
    String? donorId,
  });
  Future<DateTime?> getLastAidDate(String userId);
  Future<int> markExpiredRequests();
  Future<List<RequestModel>> getRequestsByDonor(String donorId);
}

/// Implementation of RequestRemoteDataSource using Firebase Firestore
class RequestRemoteDataSourceImpl implements RequestRemoteDataSource {
  final FirebaseFirestore _firestore;

  RequestRemoteDataSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _requestsRef =>
      _firestore.collection('requests');

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  @override
  Future<RequestModel> createRequest(RequestModel request) async {
    final docRef = await _requestsRef.add(request.toFirestore());
    final doc = await docRef.get();
    return RequestModel.fromFirestore(doc);
  }

  @override
  Future<List<RequestModel>> getOpenRequests() async {
    // Auto-resolve stale requests before reading the public feed.
    await _autoExpireOldRequests();

    final snapshot = await _requestsRef
        .where('status', isEqualTo: RequestStatus.open.name)
        .get();

    final cutoff = DateTime.now().subtract(
      const Duration(days: AppConstants.kAutoResolveDays),
    );
    final requests = snapshot.docs
        .map((doc) => RequestModel.fromFirestore(doc))
        // Defensive: drop any stale doc that slipped past the batch update.
        .where((r) => r.createdAt.isAfter(cutoff))
        .toList();
    // Sort client-side to avoid composite index requirement
    requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return requests;
  }

  /// 30-Day Automatic Resolution: marks any open request whose createdAt is
  /// older than [AppConstants.kAutoResolveDays] as expired in a single batch.
  ///
  /// Uses a single-field Firestore query and filters client-side to avoid
  /// requiring a composite index (status + createdAt).
  Future<void> _autoExpireOldRequests() async {
    final cutoff = DateTime.now().subtract(
      const Duration(days: AppConstants.kAutoResolveDays),
    );
    final cutoffTs = Timestamp.fromDate(cutoff);

    final snapshot = await _requestsRef
        .where('status', isEqualTo: RequestStatus.open.name)
        .get();

    final stale = snapshot.docs.where((doc) {
      final created = doc.data()['createdAt'];
      if (created is! Timestamp) return false;
      return created.compareTo(cutoffTs) < 0;
    }).toList();

    if (stale.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in stale) {
      batch.update(doc.reference, {'status': RequestStatus.expired.name});
    }
    await batch.commit();
  }

  @override
  Future<List<RequestModel>> getRequestsByRecipient(String recipientId) async {
    final snapshot = await _requestsRef
        .where('recipientId', isEqualTo: recipientId)
        .get();

    final requests = snapshot.docs
        .map((doc) => RequestModel.fromFirestore(doc))
        .toList();
    // Sort client-side to avoid composite index requirement
    requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return requests;
  }

  @override
  Future<RequestModel> getRequestById(String requestId) async {
    final doc = await _requestsRef.doc(requestId).get();
    if (!doc.exists) {
      throw Exception('Request not found');
    }
    return RequestModel.fromFirestore(doc);
  }

  @override
  Future<RequestModel> updateRequestStatus(
    String requestId,
    RequestStatus newStatus, {
    String? donorId,
  }) async {
    final updates = <String, dynamic>{'status': newStatus.name};

    if (newStatus == RequestStatus.matched && donorId != null) {
      updates['matchedDonorId'] = donorId;
      updates['matchedAt'] = FieldValue.serverTimestamp();
    }

    if (newStatus == RequestStatus.completed) {
      updates['completedAt'] = FieldValue.serverTimestamp();
    }

    await _requestsRef.doc(requestId).update(updates);
    return getRequestById(requestId);
  }

  @override
  Future<DateTime?> getLastAidDate(String userId) async {
    final doc = await _usersRef.doc(userId).get();
    if (!doc.exists) return null;

    final data = doc.data();
    if (data == null || data['lastAidReceivedDate'] == null) return null;

    return (data['lastAidReceivedDate'] as Timestamp).toDate();
  }

  @override
  Future<int> markExpiredRequests() async {
    final nowTs = Timestamp.fromDate(DateTime.now());
    final snapshot = await _requestsRef
        .where('status', isEqualTo: RequestStatus.open.name)
        .get();

    final expired = snapshot.docs.where((doc) {
      final exp = doc.data()['expiresAt'];
      if (exp is! Timestamp) return false;
      return exp.compareTo(nowTs) < 0;
    }).toList();

    if (expired.isEmpty) return 0;

    final batch = _firestore.batch();
    for (final doc in expired) {
      batch.update(doc.reference, {'status': RequestStatus.expired.name});
    }
    await batch.commit();

    return expired.length;
  }

  @override
  Future<List<RequestModel>> getRequestsByDonor(String donorId) async {
    final snapshot = await _requestsRef
        .where('matchedDonorId', isEqualTo: donorId)
        .get();

    final requests = snapshot.docs
        .map((doc) => RequestModel.fromFirestore(doc))
        .toList();
    // Sort client-side to avoid composite index requirement
    requests.sort((a, b) {
      final aTime = a.matchedAt ?? a.createdAt;
      final bTime = b.matchedAt ?? b.createdAt;
      return bTime.compareTo(aTime);
    });
    return requests;
  }
}
