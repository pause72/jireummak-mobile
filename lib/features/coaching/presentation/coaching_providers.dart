import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../auth/presentation/providers/auth_provider.dart';
import '../data/coaching_api.dart';
import '../data/firebase_coaching_repository.dart';
import '../domain/coaching_models.dart';
import '../domain/coaching_repository.dart';

const coachingPolicyVersion = String.fromEnvironment(
  'JIREUMMAK_AI_POLICY_VERSION',
  defaultValue: '1.0',
);

final coachingOriginProvider = Provider<Uri?>((ref) {
  const value = String.fromEnvironment('JIREUMMAK_API_BASE_URL');
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      (uri.path.isNotEmpty && uri.path != '/')) {
    return null;
  }
  if (uri.scheme == 'https') return uri;
  // HTTP는 개발 에뮬레이터에서 PC의 로컬 서버에 붙을 때만 허용한다.
  if (kDebugMode &&
      uri.scheme == 'http' &&
      {'localhost', '127.0.0.1', '10.0.2.2'}.contains(uri.host)) {
    return uri;
  }
  return null;
});

final coachingRepositoryProvider = Provider<CoachingRepository?>((ref) {
  final origin = ref.watch(coachingOriginProvider);
  final uid = ref.watch(authStateProvider.select((auth) => auth.value?.uid));
  if (origin == null || uid == null) return null;
  final auth = FirebaseAuth.instance;
  final client = http.Client();
  ref.onDispose(client.close);
  final api = CoachingApi(
    origin: origin,
    client: client,
    policyVersion: coachingPolicyVersion,
    idToken: ({required refresh}) async {
      final user = auth.currentUser;
      if (user == null || user.uid != uid) return null;
      try {
        final token = await user.getIdToken(refresh);
        return auth.currentUser?.uid == uid ? token : null;
      } on FirebaseAuthException catch (error) {
        if (error.code == 'network-request-failed') {
          throw const CoachingFailure('NETWORK', retryable: true);
        }
        throw const CoachingFailure('INVALID_TOKEN');
      }
    },
  );
  return FirebaseCoachingRepository(
    firestore: FirebaseFirestore.instance,
    auth: auth,
    uid: uid,
    api: api,
  );
});

/// 민감한 질문을 디스크에 보관하지 않고, 화면을 다시 열 때만 같은 요청을 이어간다.
class CoachingSession {
  CoachingAttempt? pending;
  String? consentRequestId;
  final Map<String, String> deleteRequestIds = {};
}

final coachingSessionsProvider = Provider<Map<String, CoachingSession>>((ref) {
  // 로그아웃하거나 계정이 바뀌면 이전 사용자의 질문과 재시도 키를 폐기한다.
  ref.watch(authStateProvider.select((auth) => auth.value?.uid));
  return {};
});
