import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:found_it/features/explore/domain/report_entity.dart';
import 'package:found_it/features/smart_search/data/models/smart_search_models.dart';
import 'package:found_it/features/smart_search/data/smart_search_remote_data_source.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_entities.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_failure.dart';
import 'package:found_it/features/smart_search/domain/repositories/smart_search_repository.dart';

class SmartSearchRepositoryImpl implements SmartSearchRepository {
  const SmartSearchRepositoryImpl({required this.remoteDataSource});

  final SmartSearchRemoteDataSource remoteDataSource;

  @override
  Future<SmartSearchResult> analyze({
    required String text,
    String? cityId,
    List<FollowUpAnswer> answers = const [],
  }) async {
    try {
      final json = await remoteDataSource.analyze(
        text: text,
        cityId: cityId,
        answers: answers,
      );
      return SmartSearchJson.resultFromJson(json);
    } catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<List<ReportEntity>> search({
    required SmartSearchFilters filters,
    required SmartReportDraft draft,
  }) async {
    try {
      final json = await remoteDataSource.search(filters: filters, draft: draft);
      return SmartSearchJson.reportsFromJson(json['results']);
    } catch (error) {
      throw _mapFailure(error);
    }
  }

  /// HTTP status / `{"error": code}` -> typed failure. Raw messages never
  /// reach the UI.
  static SmartSearchFailure _mapFailure(Object error) {
    if (error is SmartSearchFailure) return error;

    if (error is FunctionException) {
      final details = error.details;
      final code = details is Map ? details['error'] : null;
      return SmartSearchFailure(switch ((error.status, code)) {
        (429, _) || (_, 'daily_limit') => SmartSearchFailureType.dailyLimit,
        (503, _) || (_, 'ai_unavailable') => SmartSearchFailureType.aiUnavailable,
        (401, _) || (_, 'unauthorized') => SmartSearchFailureType.unauthorized,
        (400, _) || (_, 'bad_request') => SmartSearchFailureType.badRequest,
        _ => SmartSearchFailureType.unknown,
      });
    }

    if (error is TimeoutException || error is AuthRetryableFetchException) {
      return const SmartSearchFailure(SmartSearchFailureType.network);
    }
    final typeName = error.runtimeType.toString();
    if (typeName.contains('Socket') || typeName.contains('ClientException')) {
      return const SmartSearchFailure(SmartSearchFailureType.network);
    }
    return const SmartSearchFailure(SmartSearchFailureType.unknown);
  }
}
