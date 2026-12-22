import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pause72/features/coaching/domain/coaching_models.dart';
import 'package:pause72/features/coaching/domain/coaching_repository.dart';
import 'package:pause72/features/coaching/presentation/coaching_page.dart';
import 'package:pause72/features/coaching/presentation/coaching_providers.dart';
import 'package:pause72/features/home/domain/models/wish_item_model.dart';

class _TestCoachingRepository implements CoachingRepository {
  _TestCoachingRepository({this.consent = false, this.failOnce = false});

  bool consent;
  bool failOnce;
  StoredCoachingRequest? stored;
  final attempts = <CoachingAttempt>[];
  final reads = <String>[];

  @override
  Future<bool> hasConsent() async => consent;

  @override
  Future<void> grantConsent(String requestId) async => consent = true;

  @override
  Future<CoachingAdvice> requestAdvice(CoachingAttempt attempt) async {
    attempts.add(attempt);
    if (failOnce) {
      failOnce = false;
      throw const CoachingFailure('TIMEOUT', retryable: true);
    }
    return CoachingAdvice(
      id: attempt.requestId,
      summary: '대안을 살펴봐요.',
      questions: const ['얼마나 자주 쓸까요?'],
      action: '기존 물건을 먼저 살펴봐요.',
      buyReasons: const [],
      resistReasons: const [],
      isRuleBased: true,
    );
  }

  @override
  Future<StoredCoachingRequest?> readRequest(String requestId) async {
    reads.add(requestId);
    return stored;
  }

  @override
  Stream<List<CoachingAdvice>> completedFor(String wishItemId) =>
      Stream.value(const []);

  @override
  Future<void> deleteAdvice(String adviceId, String requestId) async {}
}

Future<void> _open(
  WidgetTester tester,
  _TestCoachingRepository repository, [
  CoachingSession? session,
]) async {
  await tester.pumpWidget(
    MaterialApp(
      home: CoachingScreen(
        item: WishItem(
          id: 'wish-001',
          name: '에어팟 맥스',
          createdAt: DateTime.now(),
        ),
        repository: repository,
        session: session ?? CoachingSession(),
        onSignInAgain: () async {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _sendQuestion(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField), '지금 필요한가요?');
  await tester.ensureVisible(find.text('AI 코칭 받기'));
  await tester.tap(find.text('AI 코칭 받기'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('동의를 미루면 전송하지 않고, 동의하면 답변을 표시한다', (tester) async {
    final repository = _TestCoachingRepository();
    await _open(tester, repository);
    await _sendQuestion(tester);
    expect(find.text('AI 코칭 사용 동의'), findsOneWidget);
    await tester.tap(find.text('나중에'));
    await tester.pumpAndSettle();
    expect(repository.attempts, isEmpty);

    await _sendQuestion(tester);
    await tester.tap(find.text('동의하고 코칭 받기'));
    await tester.pumpAndSettle();
    expect(repository.consent, isTrue);
    expect(repository.attempts.single.message, '지금 필요한가요?');
    expect(find.text('대안을 살펴봐요.'), findsOneWidget);
    expect(find.text('간단 안내'), findsOneWidget);
  });

  testWidgets('타임아웃 재시도는 Firestore 상태를 확인하고 같은 ID를 유지한다', (tester) async {
    final repository = _TestCoachingRepository(consent: true, failOnce: true);
    final session = CoachingSession();
    await _open(tester, repository, session);
    await _sendQuestion(tester);
    final original = repository.attempts.single.requestId;
    expect(session.pending?.requestId, original);
    await tester.ensureVisible(find.text('다시 확인'));
    await tester.tap(find.text('다시 확인'));
    await tester.pumpAndSettle();
    expect(repository.reads, [original]);
    expect(repository.attempts.map((attempt) => attempt.requestId), [
      original,
      original,
    ]);
    expect(session.pending, isNull);
    expect(find.text('대안을 살펴봐요.'), findsOneWidget);
  });

  testWidgets('화면 재진입 시 처리 중인 요청을 재전송하지 않는다', (tester) async {
    final attempt = CoachingAttempt(
      wishItemId: 'wish-001',
      message: '지금 필요한가요?',
    );
    final repository = _TestCoachingRepository(consent: true)
      ..stored = StoredCoachingRequest(
        status: 'processing',
        leaseExpiresAt: DateTime.now().add(const Duration(minutes: 1)),
      );
    final session = CoachingSession()..pending = attempt;

    await _open(tester, repository, session);

    expect(repository.reads, [attempt.requestId]);
    expect(repository.attempts, isEmpty);
    expect(find.text('이전에 보낸 질문을 처리 중이에요.'), findsOneWidget);
  });
}
