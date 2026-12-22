import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/presentation/providers/auth_provider.dart';
import '../../home/domain/models/wish_item_model.dart';
import '../domain/coaching_models.dart';
import '../domain/coaching_repository.dart';
import 'coaching_providers.dart';

class CoachingPage extends ConsumerWidget {
  const CoachingPage({super.key, required this.item});

  final WishItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(coachingRepositoryProvider);
    if (repository == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('AI 코칭')),
        body: const Center(child: Text('로그인과 코칭 서버 설정을 확인해 주세요.')),
      );
    }
    final session = ref
        .watch(coachingSessionsProvider)
        .putIfAbsent(item.id, CoachingSession.new);
    return CoachingScreen(
      key: ObjectKey(session),
      item: item,
      repository: repository,
      session: session,
      onSignInAgain: () async {
        final router = GoRouter.of(context);
        final notifier = ref.read(authProvider.notifier);
        await notifier.signOut();
        router.go('/login');
      },
    );
  }
}

class CoachingScreen extends StatefulWidget {
  const CoachingScreen({
    super.key,
    required this.item,
    required this.repository,
    required this.session,
    required this.onSignInAgain,
  });

  final WishItem item;
  final CoachingRepository repository;
  final CoachingSession session;
  final Future<void> Function() onSignInAgain;

  @override
  State<CoachingScreen> createState() => _CoachingScreenState();
}

class _CoachingScreenState extends State<CoachingScreen> {
  static const _questions = [
    '지금 꼭 필요한 물건인가요?',
    '지금 사야 할 이유가 있을까요?',
    '이미 가진 물건으로 대체할 수 있을까요?',
  ];

  late final TextEditingController _question;
  late final Stream<List<CoachingAdvice>> _history;
  CoachingAdvice? _result;
  CoachingFailure? _error;
  Timer? _slowTimer;
  bool _busy = false;
  bool _slow = false;
  bool _forceConsent = false;
  bool _waitingForConsent = false;

  @override
  void initState() {
    super.initState();
    _question = TextEditingController(text: widget.session.pending?.message);
    _history = widget.repository.completedFor(widget.item.id);
    final pending = widget.session.pending;
    if (pending != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_submit(pending, lookupOnly: true));
      });
    }
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _question.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
    } on CoachingFailure catch (error) {
      if (mounted) setState(() => _error = error);
    } catch (_) {
      if (mounted) {
        setState(() => _error = const CoachingFailure('SERVER_ERROR'));
      }
    } finally {
      _slowTimer?.cancel();
      if (mounted) {
        setState(() {
          _busy = false;
          _slow = false;
          _waitingForConsent = false;
        });
      }
    }
  }

  Future<void> _submit(
    CoachingAttempt attempt, {
    bool checkStored = false,
    bool lookupOnly = false,
  }) => _run(() async {
    if (checkStored || lookupOnly) {
      final previous = await widget.repository.readRequest(attempt.requestId);
      if (!mounted) return;
      if (previous?.advice case final advice?) {
        _displayResult(attempt, advice);
        return;
      }
      if (previous?.status == 'cancelled') {
        _clearPending(attempt);
        throw const CoachingFailure('REQUEST_CANCELLED');
      }
      if (previous?.status == 'failed' && !previous!.retryable) {
        _clearPending(attempt);
        throw CoachingFailure(previous.errorCode ?? 'SERVER_ERROR');
      }
      if (previous?.status == 'processing' &&
          (previous?.leaseExpiresAt?.isAfter(DateTime.now()) ?? true)) {
        throw const CoachingFailure('REQUEST_PROCESSING', retryable: true);
      }
      // 화면 재진입 시에는 상태만 복원한다. 재전송은 사용자가 선택했을 때 수행한다.
      if (lookupOnly) {
        throw const CoachingFailure('RETRY_PENDING', retryable: true);
      }
    } else if (widget.item.isExpired) {
      throw const CoachingFailure('WISH_ITEM_NOT_ACTIVE');
    }

    if (!_forceConsent && await widget.repository.hasConsent()) {
      if (!mounted) return;
    } else {
      if (!mounted) return;
      setState(() => _waitingForConsent = true);
      final granted = await _showConsent();
      if (!mounted || granted != true) return;
      setState(() => _waitingForConsent = false);
      final id = widget.session.consentRequestId ??=
          CoachingAttempt.newRequestId();
      await widget.repository.grantConsent(id);
      widget.session.consentRequestId = null;
      _forceConsent = false;
      if (!mounted) return;
    }

    // 사용자가 전송을 확정한 뒤에만 요청을 기억한다.
    widget.session.pending = attempt;
    _slowTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) setState(() => _slow = true);
    });
    try {
      final advice = await widget.repository.requestAdvice(attempt);
      _displayResult(attempt, advice);
    } on CoachingFailure catch (error) {
      _forceConsent = error.code == 'CONSENT_REQUIRED';
      if (!error.retryable && !_forceConsent) _clearPending(attempt);
      rethrow;
    }
  });

  void _displayResult(CoachingAttempt attempt, CoachingAdvice advice) {
    _clearPending(attempt);
    if (mounted) setState(() => _result = advice);
  }

  void _clearPending(CoachingAttempt attempt) {
    if (widget.session.pending?.requestId == attempt.requestId) {
      widget.session.pending = null;
    }
  }

  void _sendQuestion() {
    final message = _question.text.trim();
    if (message.isEmpty || message.length > 2000) {
      setState(() => _error = const CoachingFailure('INVALID_INPUT'));
      return;
    }
    FocusScope.of(context).unfocus();
    final pending = widget.session.pending;
    if (pending != null && pending.message == message) {
      unawaited(_submit(pending, checkStored: true));
      return;
    }
    unawaited(
      _submit(CoachingAttempt(wishItemId: widget.item.id, message: message)),
    );
  }

  Future<bool?> _showConsent() {
    return showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI 코칭 사용 동의',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              const Text(
                '코칭을 요청하면 상품명, 가격, 카테고리, 구매 이유와 직접 입력한 질문을 '
                '지름막 서버로 보냅니다. 서버는 이메일·전화번호·카드번호 패턴을 가린 뒤 '
                'Jev의 역할 선택과 OpenAI 또는 Claude의 답변 생성에 필요한 정보를 전달합니다.',
              ),
              const SizedBox(height: 8),
              const Text('코칭 기록 보관 기준은 90일입니다. AI 답변은 구매 판단에 참고해 주세요.'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('동의하고 코칭 받기'),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('나중에'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(CoachingAdvice advice) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('이 코칭 답변을 삭제할까요?'),
        content: const Text('저장된 답변이 코칭 이력에서 삭제됩니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run(() async {
      final id = widget.session.deleteRequestIds.putIfAbsent(
        advice.id,
        CoachingAttempt.newRequestId,
      );
      await widget.repository.deleteAdvice(advice.id, id);
      widget.session.deleteRequestIds.remove(advice.id);
      if (mounted) setState(() => _result = null);
    });
  }

  String _errorMessage(CoachingFailure error) => switch (error.code) {
    'INVALID_TOKEN' => '로그인 정보가 만료됐어요. 다시 로그인해 주세요.',
    'CONSENT_REQUIRED' => 'AI 사용 동의가 필요해요. 다시 질문하면 동의 화면이 열려요.',
    'WISH_ITEM_NOT_FOUND' => '구매 보류 항목을 찾을 수 없어요.',
    'WISH_ITEM_NOT_ACTIVE' => '보류가 끝난 항목이에요.',
    'QUOTA_EXCEEDED' => 'AI 코칭 사용 한도에 도달했어요.',
    'RATE_LIMITED' => '짧은 시간에 여러 번 요청했어요. 잠시 후 다시 시도해 주세요.',
    'REQUEST_PROCESSING' => '이전에 보낸 질문을 처리 중이에요.',
    'REQUEST_CANCELLED' => '이 코칭 요청은 취소됐어요.',
    'RETRY_PENDING' => '이전 질문이 아직 완료되지 않았어요.',
    'TIMEOUT' ||
    'PROVIDER_TIMEOUT' ||
    'PROCESSING_TIMEOUT' => '답변이 지연됐어요. 다시 확인해 주세요.',
    'NETWORK' => '인터넷 연결을 확인해 주세요.',
    'GUARDRAIL_BLOCKED' => '구매에 관해 궁금한 내용을 다른 표현으로 적어 주세요.',
    'INVALID_INPUT' => '질문을 1~2,000자로 입력해 주세요.',
    _ => '지금은 코칭을 이용하기 어려워요. 잠시 후 다시 시도해 주세요.',
  };

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final pending = widget.session.pending;
    final error = _error;
    final resetAt = error?.resetAt?.toLocal();
    final localizations = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI 구매 코칭'),
        actions: [
          if (result != null)
            PopupMenuButton<String>(
              tooltip: '답변 옵션',
              enabled: !_busy,
              onSelected: (_) => _confirmDelete(result),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'delete', child: Text('이 답변 삭제')),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.item.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (widget.item.price != null) Text(widget.item.formattedPrice),
              const SizedBox(height: 20),
              if (_busy && !_waitingForConsent) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(_slow ? '조금 더 걸리고 있어요' : '요청을 확인하고 있어요'),
                ),
                const SizedBox(height: 12),
              ],
              if (error != null) ...[
                Semantics(liveRegion: true, child: Text(_errorMessage(error))),
                if (resetAt != null)
                  Text(
                    '다시 요청 가능: ${localizations.formatShortDate(resetAt)} '
                    '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(resetAt))}',
                  ),
                if (error.code == 'INVALID_TOKEN')
                  TextButton(
                    onPressed: _busy ? null : () => _run(widget.onSignInAgain),
                    child: const Text('다시 로그인'),
                  )
                else if (error.retryable && pending != null)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _submit(pending, checkStored: true),
                    child: const Text('다시 확인'),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('AI 없이 계속하기'),
                ),
              ],
              if (result != null) ...[
                if (result.isRuleBased)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(label: Text('간단 안내')),
                  ),
                _AdviceCard(title: '구매 상황 요약', lines: [result.summary]),
                _AdviceCard(title: '다시 생각해볼 질문', lines: result.questions),
                _AdviceCard(title: '다음 행동', lines: [result.action]),
                if (result.buyReasons.isNotEmpty ||
                    result.resistReasons.isNotEmpty)
                  ExpansionTile(
                    title: const Text('판단에 참고할 이유'),
                    children: [
                      if (result.buyReasons.isNotEmpty)
                        _AdviceCard(
                          title: '구매를 고려할 이유',
                          lines: result.buyReasons,
                        ),
                      if (result.resistReasons.isNotEmpty)
                        _AdviceCard(
                          title: '잠시 멈출 이유',
                          lines: result.resistReasons,
                        ),
                    ],
                  ),
                const Text('AI 답변은 참고용이며 최종 결정은 사용자에게 있습니다.'),
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _question.clear();
                          _result = null;
                          _error = null;
                        }),
                  child: const Text('다시 질문하기'),
                ),
              ] else ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final question in _questions)
                      ActionChip(
                        label: Text(question),
                        onPressed: _busy
                            ? null
                            : () => _question.text = question,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _question,
                  enabled: !_busy,
                  decoration: const InputDecoration(labelText: '구매에 관해 궁금한 점'),
                  maxLength: 2000,
                  minLines: 2,
                  maxLines: 4,
                ),
                FilledButton(
                  onPressed: _busy ? null : _sendQuestion,
                  child: const Text('AI 코칭 받기'),
                ),
              ],
              const SizedBox(height: 16),
              StreamBuilder<List<CoachingAdvice>>(
                key: const ValueKey('coaching-history'),
                stream: _history,
                builder: (context, snapshot) {
                  final history = snapshot.data ?? const <CoachingAdvice>[];
                  final latest = result ?? history.firstOrNull;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (latest?.dailyRemaining != null ||
                          latest?.monthlyRemaining != null)
                        Text(
                          '최근 응답 기준 · 오늘 ${latest?.dailyRemaining ?? '—'}회 · '
                          '이번 달 ${latest?.monthlyRemaining ?? '—'}회 남음',
                        ),
                      ExpansionTile(
                        title: const Text('저장된 코칭 답변'),
                        children: [
                          if (snapshot.hasError)
                            const ListTile(title: Text('저장된 답변을 불러오지 못했어요.')),
                          if (!snapshot.hasError && history.isEmpty)
                            ListTile(
                              title: Text(
                                snapshot.connectionState ==
                                        ConnectionState.waiting
                                    ? '답변을 불러오고 있어요.'
                                    : '아직 저장된 답변이 없어요.',
                              ),
                            ),
                          for (final item in history)
                            ListTile(
                              title: Text(
                                item.summary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                item.isRuleBased ? '간단 안내' : 'AI 답변',
                              ),
                              onTap: _busy
                                  ? null
                                  : () => setState(() {
                                      _result = item;
                                      _error = null;
                                    }),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdviceCard extends StatelessWidget {
  const _AdviceCard({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          for (final line in lines)
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(line)),
          if (lines.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('추가 질문이 없어요.'),
            ),
        ],
      ),
    ),
  );
}
