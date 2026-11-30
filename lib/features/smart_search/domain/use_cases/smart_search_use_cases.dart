import 'package:found_it/features/explore/domain/report_entity.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_entities.dart';
import 'package:found_it/features/smart_search/domain/repositories/smart_search_repository.dart';

/// Turns the user's own words into filters + a draft report + results.
class AnalyzeDescriptionUseCase {
  const AnalyzeDescriptionUseCase(this._repository);

  final SmartSearchRepository _repository;

  Future<SmartSearchResult> call({
    required String text,
    String? cityId,
    List<FollowUpAnswer> answers = const [],
  }) =>
      _repository.analyze(text: text, cityId: cityId, answers: answers);
}

/// Searches again after the user removed a filter chip.
class RefineSmartSearchUseCase {
  const RefineSmartSearchUseCase(this._repository);

  final SmartSearchRepository _repository;

  Future<List<ReportEntity>> call({
    required SmartSearchFilters filters,
    required SmartReportDraft draft,
  }) =>
      _repository.search(filters: filters, draft: draft);
}
