import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/coaching_models.dart';
import '../domain/coaching_repository.dart';
import 'coaching_api.dart';

class FirebaseCoachingRepository implements CoachingRepository {
  const FirebaseCoachingRepository({
    required this.firestore,
    required this.auth,
    required this.uid,
    required this.api,
  });

  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  final String uid;
  final CoachingApi api;

  DocumentReference<Map<String, dynamic>> get _profile =>
      firestore.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _records =>
      _profile.collection('aiCoaching');

  @override
  Future<bool> hasConsent() async {
    final profile = await _read(
      () => _profile.get(const GetOptions(source: Source.server)),
    );
    final consent = profile.data()?['aiConsent'];
    return consent is Map &&
        consent['status'] == 'granted' &&
        consent['policyVersion'] == api.policyVersion;
  }

  @override
  Future<void> grantConsent(String requestId) => api.grantConsent(requestId);

  @override
  Future<CoachingAdvice> requestAdvice(CoachingAttempt attempt) =>
      api.requestAdvice(attempt);

  @override
  Future<void> deleteAdvice(String adviceId, String requestId) =>
      api.deleteAdvice(adviceId, requestId);

  @override
  Future<StoredCoachingRequest?> readRequest(String requestId) async {
    final snapshot = await _read(
      () =>
          _records.doc(requestId).get(const GetOptions(source: Source.server)),
    );
    final data = snapshot.data();
    final status = data?['status'];
    if (data == null || status is! String) return null;
    return StoredCoachingRequest(
      status: status,
      advice: _parseCompleted(snapshot.id, data),
      leaseExpiresAt: (data['leaseExpiresAt'] as Timestamp?)?.toDate(),
      errorCode: data['errorCode'] as String?,
      retryable: data['retryable'] == true,
    );
  }

  @override
  Stream<List<CoachingAdvice>> completedFor(String wishItemId) {
    // 이 쿼리에 필요한 wishItemId + createdAt 인덱스는 firebase.dev.json으로 적용한다.
    return _records
        .where('wishItemId', isEqualTo: wishItemId)
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots()
        .map(
          (snapshot) => [
            if (auth.currentUser?.uid == uid)
              for (final document in snapshot.docs)
                ?_parseCompleted(document.id, document.data()),
          ],
        );
  }

  CoachingAdvice? _parseCompleted(String id, Map<String, dynamic> data) {
    // 사용자가 볼 수 있는 이력은 완료된 문서만 포함한다.
    if (data['status'] != 'completed') return null;
    final advice = data['advice'];
    if (advice is! Map<String, dynamic> || advice['adviceId'] != id) {
      return null;
    }
    try {
      return CoachingAdvice.fromJson(advice);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<T> _read<T>(Future<T> Function() read) async {
    if (auth.currentUser?.uid != uid) {
      throw const CoachingFailure('INVALID_TOKEN');
    }
    try {
      final result = await read().timeout(const Duration(seconds: 8));
      if (auth.currentUser?.uid != uid) {
        throw const CoachingFailure('INVALID_TOKEN');
      }
      return result;
    } on FirebaseException catch (error) {
      if (error.code == 'unauthenticated' ||
          error.code == 'permission-denied') {
        throw const CoachingFailure('INVALID_TOKEN');
      }
      throw const CoachingFailure('STORAGE_UNAVAILABLE', retryable: true);
    } on TimeoutException {
      throw const CoachingFailure('NETWORK', retryable: true);
    }
  }
}
