import 'package:equatable/equatable.dart';

/// What went wrong with a smart search. The raw server error is never shown.
enum SmartSearchFailureType {
  /// 400 `bad_request`: the text is too short / too long (5..2000).
  badRequest,

  /// 401 `unauthorized`: the session expired.
  unauthorized,

  /// 429 `daily_limit`: 20 smart searches used today.
  dailyLimit,

  /// 503 `ai_unavailable`: Gemini is down / busy.
  aiUnavailable,

  /// No connection / timeout.
  network,

  /// Anything else (500 `internal`, bad JSON...).
  unknown,
}

class SmartSearchFailure extends Equatable implements Exception {
  const SmartSearchFailure(this.type);

  final SmartSearchFailureType type;

  /// Retrying can help (not for the daily limit / a bad text / a lost session).
  bool get isRetryable =>
      type == SmartSearchFailureType.aiUnavailable ||
      type == SmartSearchFailureType.network ||
      type == SmartSearchFailureType.unknown;

  @override
  List<Object?> get props => [type];

  @override
  String toString() => 'SmartSearchFailure(${type.name})';
}
