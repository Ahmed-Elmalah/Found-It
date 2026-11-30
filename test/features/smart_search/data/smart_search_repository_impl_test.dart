import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:found_it/core/models/report_type.dart';
import 'package:found_it/features/smart_search/data/smart_search_remote_data_source.dart';
import 'package:found_it/features/smart_search/data/smart_search_repository_impl.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_entities.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_failure.dart';

import '../smart_search_fixtures.dart';

class _FakeRemote implements SmartSearchRemoteDataSource {
  Map<String, dynamic> response = analyzeJson();
  Object? error;
  Map<String, dynamic>? lastSearch;

  @override
  Future<Map<String, dynamic>> analyze({
    required String text,
    String? cityId,
    List<FollowUpAnswer> answers = const [],
  }) async {
    if (error != null) throw error!;
    return response;
  }

  @override
  Future<Map<String, dynamic>> search({
    required SmartSearchFilters filters,
    required SmartReportDraft draft,
  }) async {
    if (error != null) throw error!;
    return {'results': [reportRow(id: 'x')]};
  }
}

void main() {
  late _FakeRemote remote;
  late SmartSearchRepositoryImpl repository;

  setUp(() {
    remote = _FakeRemote();
    repository = SmartSearchRepositoryImpl(remoteDataSource: remote);
  });

  test('parses the real analyze response', () async {
    final result = await repository.analyze(text: 'محفظة بني');

    expect(result.intent, SmartSearchIntent.lost);
    expect(result.followUpQuestion, isNull);
    expect(result.filters.searchType, ReportType.found);
    expect(result.filters.categoryId, walletsId);
    expect(result.filters.areaIds, [maadiId, downtownId]);
    expect(result.filters.dateFrom, '2026-11-25');
    expect(result.draft.type, ReportType.lost);
    expect(result.draft.privateDetails, contains('200'));
    expect(result.draft.description, isNot(contains('200')));
    expect(result.results.single.title, 'محفظة جلد بني');
    expect(result.results.single.type, ReportType.found);
    expect(result.remainingToday, 18);
  });

  test('an empty follow-up question becomes null', () async {
    remote.response = analyzeJson(followUp: '  ');
    expect((await repository.analyze(text: 'x')).followUpQuestion, isNull);

    remote.response = analyzeJson(followUp: 'Leather or fabric?');
    expect((await repository.analyze(text: 'x')).followUpQuestion, 'Leather or fabric?');
  });

  test('search mode returns the reports', () async {
    final result = analyzeResult();
    final reports = await repository.search(filters: result.filters, draft: result.draft);
    expect(reports.single.id, 'x');
  });

  group('maps errors to typed failures', () {
    Future<SmartSearchFailureType> failureOf(Object error) async {
      remote.error = error;
      try {
        await repository.analyze(text: 'x');
      } on SmartSearchFailure catch (f) {
        return f.type;
      }
      fail('no failure thrown');
    }

    test('HTTP status / error code', () async {
      expect(
        await failureOf(const FunctionException(status: 429, details: {'error': 'daily_limit'})),
        SmartSearchFailureType.dailyLimit,
      );
      expect(
        await failureOf(const FunctionException(status: 503, details: {'error': 'ai_unavailable'})),
        SmartSearchFailureType.aiUnavailable,
      );
      expect(
        await failureOf(const FunctionException(status: 401, details: {'error': 'unauthorized'})),
        SmartSearchFailureType.unauthorized,
      );
      expect(
        await failureOf(const FunctionException(status: 400, details: {'error': 'bad_request'})),
        SmartSearchFailureType.badRequest,
      );
      expect(
        await failureOf(const FunctionException(status: 500, details: {'error': 'internal'})),
        SmartSearchFailureType.unknown,
      );
    });

    test('network and anything else', () async {
      expect(await failureOf(TimeoutException('slow')), SmartSearchFailureType.network);
      expect(await failureOf(const FormatException('bad')), SmartSearchFailureType.unknown);
    });

    test('only transient failures can be retried', () {
      expect(const SmartSearchFailure(SmartSearchFailureType.aiUnavailable).isRetryable, isTrue);
      expect(const SmartSearchFailure(SmartSearchFailureType.network).isRetryable, isTrue);
      expect(const SmartSearchFailure(SmartSearchFailureType.dailyLimit).isRetryable, isFalse);
      expect(const SmartSearchFailure(SmartSearchFailureType.badRequest).isRetryable, isFalse);
    });
  });
}
