import 'package:found_it/features/explore/domain/report_entity.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_entities.dart';

abstract interface class SmartSearchRepository {
  /// `ai-search` mode "analyze": the AI reads [text] (+ the follow-up
  /// [answers]) and returns filters, a draft report and the results.
  /// Counts against the daily limit.
  Future<SmartSearchResult> analyze({
    required String text,
    String? cityId,
    List<FollowUpAnswer> answers = const [],
  });

  /// `ai-search` mode "search": searches again with edited [filters]
  /// (not counted against the daily limit).
  Future<List<ReportEntity>> search({
    required SmartSearchFilters filters,
    required SmartReportDraft draft,
  });
}
