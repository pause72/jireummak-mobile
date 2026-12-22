import 'coaching_models.dart';

abstract interface class CoachingRepository {
  Future<bool> hasConsent();
  Future<void> grantConsent(String requestId);
  Future<CoachingAdvice> requestAdvice(CoachingAttempt attempt);
  Future<StoredCoachingRequest?> readRequest(String requestId);
  Stream<List<CoachingAdvice>> completedFor(String wishItemId);
  Future<void> deleteAdvice(String adviceId, String requestId);
}
