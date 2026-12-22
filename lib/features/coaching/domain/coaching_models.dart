import 'package:uuid/uuid.dart';

/// 새 질문은 새 ID를 갖고, 동일한 질문을 재시도할 때는 이 객체를 재사용한다.
class CoachingAttempt {
  CoachingAttempt({required this.wishItemId, required this.message})
    : requestId = newRequestId();

  final String wishItemId;
  final String message;
  final String requestId;

  static String newRequestId() => const Uuid().v4();
}

class CoachingAdvice {
  const CoachingAdvice({
    required this.id,
    required this.summary,
    required this.questions,
    required this.action,
    required this.buyReasons,
    required this.resistReasons,
    required this.isRuleBased,
    this.dailyRemaining,
    this.monthlyRemaining,
  });

  factory CoachingAdvice.fromJson(Map<String, dynamic> json) {
    String requiredText(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw const FormatException('Incomplete coaching response');
      }
      return value;
    }

    List<String> strings(String key) {
      final list = json[key];
      if (list is! List || list.any((value) => value is! String)) {
        throw const FormatException('Invalid coaching list');
      }
      return List<String>.unmodifiable(list.cast<String>());
    }

    final provider = requiredText('provider');
    if (json['status'] != 'completed' ||
        !{'openai', 'claude', 'rule'}.contains(provider)) {
      throw const FormatException('Invalid coaching status');
    }
    final usage = json['usage'];
    return CoachingAdvice(
      id: requiredText('adviceId'),
      summary: requiredText('summary'),
      questions: strings('questions'),
      action: requiredText('action'),
      buyReasons: strings('buyReasons'),
      resistReasons: strings('resistReasons'),
      isRuleBased: provider == 'rule',
      dailyRemaining: usage is Map ? usage['dailyRemaining'] as int? : null,
      monthlyRemaining: usage is Map ? usage['monthlyRemaining'] as int? : null,
    );
  }

  final String id;
  final String summary;
  final List<String> questions;
  final List<String> buyReasons;
  final List<String> resistReasons;
  final String action;
  final bool isRuleBased;
  final int? dailyRemaining;
  final int? monthlyRemaining;
}

class CoachingFailure implements Exception {
  const CoachingFailure(this.code, {this.retryable = false, this.resetAt});

  final String code;
  final bool retryable;
  final DateTime? resetAt;
}

class StoredCoachingRequest {
  const StoredCoachingRequest({
    required this.status,
    this.advice,
    this.leaseExpiresAt,
    this.errorCode,
    this.retryable = false,
  });

  final String status;
  final CoachingAdvice? advice;
  final DateTime? leaseExpiresAt;
  final String? errorCode;
  final bool retryable;
}
