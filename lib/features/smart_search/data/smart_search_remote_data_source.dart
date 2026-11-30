import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:found_it/features/smart_search/data/models/smart_search_models.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_entities.dart';

/// All calls to the `ai-search` Edge Function. Cubits and screens never import
/// `supabase_flutter`.
abstract interface class SmartSearchRemoteDataSource {
  /// Mode "analyze": returns the raw JSON response.
  Future<Map<String, dynamic>> analyze({
    required String text,
    String? cityId,
    List<FollowUpAnswer> answers,
  });

  /// Mode "search": returns the raw JSON response (`{results: [...]}`).
  Future<Map<String, dynamic>> search({
    required SmartSearchFilters filters,
    required SmartReportDraft draft,
  });
}

class SmartSearchRemoteDataSourceImpl implements SmartSearchRemoteDataSource {
  const SmartSearchRemoteDataSourceImpl(this._supabase);

  static const functionName = 'ai-search';

  final SupabaseClient _supabase;

  @override
  Future<Map<String, dynamic>> analyze({
    required String text,
    String? cityId,
    List<FollowUpAnswer> answers = const [],
  }) {
    return _invoke({
      'mode': 'analyze',
      'text': text,
      'city_id': ?cityId,
      if (answers.isNotEmpty)
        'answers': [
          for (final a in answers) {'question': a.question, 'answer': a.answer},
        ],
    });
  }

  @override
  Future<Map<String, dynamic>> search({
    required SmartSearchFilters filters,
    required SmartReportDraft draft,
  }) {
    return _invoke({
      'mode': 'search',
      'filters': SmartSearchJson.filtersToJson(filters),
      'draft': SmartSearchJson.draftToJson(draft),
    });
  }

  Future<Map<String, dynamic>> _invoke(Map<String, dynamic> body) async {
    final response = await _supabase.functions.invoke(functionName, body: body);
    final data = response.data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const FormatException('ai-search returned no JSON object');
  }
}
