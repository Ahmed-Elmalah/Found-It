import 'package:found_it/core/models/report_type.dart';
import 'package:found_it/features/explore/data/models/report_model.dart';
import 'package:found_it/features/explore/domain/report_entity.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_entities.dart';

/// JSON <-> entities for the `ai-search` Edge Function (docs/api_sprint2.md §11).
abstract final class SmartSearchJson {
  static SmartSearchResult resultFromJson(Map<String, dynamic> json) {
    final question = json['follow_up_question'];
    return SmartSearchResult(
      intent: SmartSearchIntent.fromJson(json['intent']),
      followUpQuestion:
          question is String && question.trim().isNotEmpty ? question.trim() : null,
      missing: _strings(json['missing']),
      filters: filtersFromJson(_map(json['filters'])),
      draft: draftFromJson(_map(json['draft'])),
      results: reportsFromJson(json['results']),
      remainingToday: (json['remaining_today'] as num?)?.toInt(),
    );
  }

  static SmartSearchFilters filtersFromJson(Map<String, dynamic> json) {
    final type = json['search_type'];
    return SmartSearchFilters(
      cityId: json['city_id'] as String? ?? '',
      searchType: type == 'lost' || type == 'found' ? ReportType.fromDb(type as String) : null,
      categoryId: json['category_id'] as String?,
      areaIds: _strings(json['area_ids']),
      dateFrom: json['date_from'] as String?,
      dateTo: json['date_to'] as String?,
      keywords: _strings(json['keywords']),
    );
  }

  static Map<String, dynamic> filtersToJson(SmartSearchFilters f) => {
        'city_id': f.cityId,
        'search_type': f.searchType?.dbValue,
        'category_id': f.categoryId,
        'area_ids': f.areaIds,
        'date_from': f.dateFrom,
        'date_to': f.dateTo,
        'keywords': f.keywords,
      };

  static SmartReportDraft draftFromJson(Map<String, dynamic> json) {
    return SmartReportDraft(
      type: ReportType.fromDb(json['type'] as String? ?? 'lost'),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      privateDetails: json['private_details'] as String? ?? '',
      categoryId: json['category_id'] as String?,
      cityId: json['city_id'] as String? ?? '',
      areaId: json['area_id'] as String?,
      itemDate: json['item_date'] as String? ?? '',
    );
  }

  static Map<String, dynamic> draftToJson(SmartReportDraft d) => {
        'type': d.type.dbValue,
        'title': d.title,
        'description': d.description,
        'category_id': d.categoryId,
      };

  static List<ReportEntity> reportsFromJson(Object? rows) {
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((row) => ReportModel.fromJson(Map<String, dynamic>.from(row)).toEntity())
        .toList(growable: false);
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};

  static List<String> _strings(Object? value) => value is List
      ? value.whereType<String>().toList(growable: false)
      : const [];
}
