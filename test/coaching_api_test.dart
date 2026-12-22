import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pause72/features/coaching/data/coaching_api.dart';
import 'package:pause72/features/coaching/domain/coaching_models.dart';

void main() {
  test('refreshes a 401 once and preserves the request ID and body', () async {
    final attempt = CoachingAttempt(wishItemId: 'wish-001', message: '필요할까요?');
    final attempts = <http.Request>[];
    final refreshes = <bool>[];
    final client = MockClient((request) async {
      attempts.add(request);
      if (attempts.length == 1) return http.Response('', 401);
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'requestId': attempt.requestId,
            'adviceId': attempt.requestId,
            'status': 'completed',
            'provider': 'rule',
            'summary': '구매 이유를 고려해 봐요.',
            'questions': ['언제 사용할까요?'],
            'action': '이미 가진 대안을 찾아봐요.',
            'buyReasons': [],
            'resistReasons': [],
          }),
        ),
        200,
      );
    });
    final api = CoachingApi(
      origin: Uri.parse('https://coaching.example.test'),
      client: client,
      policyVersion: '1.0',
      idToken: ({required refresh}) async {
        refreshes.add(refresh);
        return refresh ? 'new-token' : 'original-token';
      },
    );

    final result = await api.requestAdvice(attempt);

    expect(refreshes, [false, true]);
    expect(attempts, hasLength(2));
    expect(attempts.first.url.path, '/v1/agent/advice');
    expect(attempts.first.headers['authorization'], 'Bearer original-token');
    expect(attempts.last.headers['authorization'], 'Bearer new-token');
    expect(attempts.first.headers['x-request-id'], attempt.requestId);
    expect(attempts.last.headers['x-request-id'], attempt.requestId);
    expect(attempts.first.body, attempts.last.body);
    expect(jsonDecode(attempts.last.body), {
      'adviceType': 'coaching',
      'wishItemId': 'wish-001',
      'userMessage': '필요할까요?',
    });
    expect(result.summary, '구매 이유를 고려해 봐요.');
    expect(result.isRuleBased, isTrue);
  });

  test('turns a non-matching response into a retryable format error', () async {
    final api = CoachingApi(
      origin: Uri.parse('https://coaching.example.test'),
      client: MockClient(
        (_) async => http.Response('{"requestId":"other"}', 200),
      ),
      policyVersion: '1.0',
      idToken: ({required refresh}) async => 'token',
    );
    await expectLater(
      api.requestAdvice(CoachingAttempt(wishItemId: 'wish-001', message: '질문')),
      throwsA(
        isA<CoachingFailure>()
            .having((error) => error.code, 'code', 'INVALID_RESPONSE')
            .having((error) => error.retryable, 'retryable', isTrue),
      ),
    );
  });
}
