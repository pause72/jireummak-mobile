import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/coaching_models.dart';

typedef CoachingIdToken = Future<String?> Function({required bool refresh});

class CoachingApi {
  CoachingApi({
    required this.origin,
    required this.client,
    required this.idToken,
    required this.policyVersion,
    this.timeout = const Duration(seconds: 30),
  });

  final Uri origin;
  final http.Client client;
  final CoachingIdToken idToken;
  final String policyVersion;
  final Duration timeout;

  Future<void> grantConsent(String requestId) async {
    await _call('PATCH', '/v1/agent/consent', requestId, 200, {
      'status': 'granted',
      'policyVersion': policyVersion,
    });
  }

  Future<CoachingAdvice> requestAdvice(CoachingAttempt attempt) async {
    final response =
        await _call('POST', '/v1/agent/advice', attempt.requestId, 200, {
          'adviceType': 'coaching',
          'wishItemId': attempt.wishItemId,
          'userMessage': attempt.message,
        });
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is! Map<String, dynamic> ||
          json['requestId'] != attempt.requestId ||
          json['adviceId'] != attempt.requestId) {
        throw const FormatException('Unexpected coaching request ID');
      }
      return CoachingAdvice.fromJson(json);
    } on FormatException {
      throw const CoachingFailure('INVALID_RESPONSE', retryable: true);
    } on TypeError {
      throw const CoachingFailure('INVALID_RESPONSE', retryable: true);
    }
  }

  Future<void> deleteAdvice(String adviceId, String requestId) async {
    await _call(
      'DELETE',
      '/v1/agent/advice/${Uri.encodeComponent(adviceId)}',
      requestId,
      204,
    );
  }

  Future<http.Response> _call(
    String method,
    String path,
    String requestId,
    int expectedStatus, [
    Map<String, dynamic>? body,
  ]) async {
    final abort = Completer<void>();
    try {
      return await (() async {
        var response = await _send(method, path, requestId, body, false, abort);
        // 자동 갱신은 한 번만 시도하며 최초 요청 ID와 본문을 그대로 유지한다.
        if (response.statusCode == 401) {
          response = await _send(method, path, requestId, body, true, abort);
        }
        if (response.statusCode != expectedStatus) throw _failure(response);
        return response;
      })().timeout(
        timeout,
        onTimeout: () {
          abort.complete();
          throw const CoachingFailure('TIMEOUT', retryable: true);
        },
      );
    } on http.ClientException {
      throw const CoachingFailure('NETWORK', retryable: true);
    } on TimeoutException {
      throw const CoachingFailure('TIMEOUT', retryable: true);
    }
  }

  Future<http.Response> _send(
    String method,
    String path,
    String requestId,
    Map<String, dynamic>? body,
    bool refresh,
    Completer<void> abort,
  ) async {
    final token = await idToken(refresh: refresh);
    if (abort.isCompleted) {
      throw const CoachingFailure('TIMEOUT', retryable: true);
    }
    if (token == null || token.isEmpty) {
      throw const CoachingFailure('INVALID_TOKEN');
    }
    final request =
        http.AbortableRequest(
            method,
            origin.resolve(path),
            abortTrigger: abort.future,
          )
          // Firebase 토큰이 설정한 API 주소를 벗어나지 않도록 리다이렉트를 따라가지 않는다.
          ..followRedirects = false
          ..headers['Authorization'] = 'Bearer $token'
          ..headers['X-Request-Id'] = requestId
          ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    return http.Response.fromStream(await client.send(request));
  }

  CoachingFailure _failure(http.Response response) {
    if (response.statusCode == 401) {
      return const CoachingFailure('INVALID_TOKEN');
    }
    Map<String, dynamic>? detail;
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is Map<String, dynamic> &&
          json['error'] is Map<String, dynamic>) {
        detail = json['error'] as Map<String, dynamic>;
      }
    } on FormatException {
      // 프록시 HTML 등 JSON이 아닌 경우에는 상태 코드에 맞는 안내만 사용한다.
    }
    final code = detail?['code'];
    final seconds = int.tryParse(response.headers['retry-after'] ?? '');
    final reset = detail?['resetAt'];
    return CoachingFailure(
      code is String ? code : 'SERVER_ERROR',
      retryable:
          detail?['retryable'] == true ||
          (detail == null && response.statusCode >= 500),
      resetAt:
          (reset is String ? DateTime.tryParse(reset) : null) ??
          (seconds == null
              ? null
              : DateTime.now().add(Duration(seconds: seconds))),
    );
  }
}
