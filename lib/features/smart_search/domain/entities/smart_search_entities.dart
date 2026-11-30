import 'package:equatable/equatable.dart';

import 'package:found_it/core/models/report_type.dart';
import 'package:found_it/features/explore/domain/report_entity.dart';

/// What the user said happened, as understood by the AI.
enum SmartSearchIntent {
  lost,
  found,
  unclear;

  static SmartSearchIntent fromJson(Object? value) => switch (value) {
        'lost' => SmartSearchIntent.lost,
        'found' => SmartSearchIntent.found,
        _ => SmartSearchIntent.unclear,
      };
}

/// The search filters the AI built from the description. Every chip on the
/// screen is one of these fields; removing a chip clears it and searches
/// again (`ai-search` mode "search").
class SmartSearchFilters extends Equatable {
  const SmartSearchFilters({
    required this.cityId,
    this.searchType,
    this.categoryId,
    this.areaIds = const [],
    this.dateFrom,
    this.dateTo,
    this.keywords = const [],
  });

  final String cityId;

  /// The type of the reports to show (`found` when the user lost something),
  /// `null` = both.
  final ReportType? searchType;
  final String? categoryId;
  final List<String> areaIds;

  /// `YYYY-MM-DD`, both null or both set.
  final String? dateFrom;
  final String? dateTo;
  final List<String> keywords;

  bool get hasDate => dateFrom != null || dateTo != null;

  SmartSearchFilters withoutCategory() => _copy(clearCategory: true);

  SmartSearchFilters withoutArea(String areaId) =>
      _copy(areaIds: areaIds.where((id) => id != areaId).toList());

  SmartSearchFilters withoutDate() => _copy(clearDate: true);

  SmartSearchFilters _copy({
    List<String>? areaIds,
    bool clearCategory = false,
    bool clearDate = false,
  }) {
    return SmartSearchFilters(
      cityId: cityId,
      searchType: searchType,
      categoryId: clearCategory ? null : categoryId,
      areaIds: areaIds ?? this.areaIds,
      dateFrom: clearDate ? null : dateFrom,
      dateTo: clearDate ? null : dateTo,
      keywords: keywords,
    );
  }

  @override
  List<Object?> get props =>
      [cityId, searchType, categoryId, areaIds, dateFrom, dateTo, keywords];
}

/// A report draft the AI wrote from the description, used to pre-fill
/// Create Report ("Report it as Lost"). Money, names on cards and numbers are
/// in [privateDetails], never in [description].
class SmartReportDraft extends Equatable {
  const SmartReportDraft({
    required this.type,
    required this.title,
    required this.description,
    required this.privateDetails,
    required this.cityId,
    required this.itemDate,
    this.categoryId,
    this.areaId,
  });

  final ReportType type;
  final String title;
  final String description;
  final String privateDetails;
  final String? categoryId;
  final String cityId;
  final String? areaId;

  /// `YYYY-MM-DD`.
  final String itemDate;

  @override
  List<Object?> get props =>
      [type, title, description, privateDetails, categoryId, cityId, areaId, itemDate];
}

/// One question the AI asked and the user's answer (sent back on the next
/// analyze call, max 2).
class FollowUpAnswer extends Equatable {
  const FollowUpAnswer({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  List<Object?> get props => [question, answer];
}

/// The full answer of `ai-search` mode "analyze".
class SmartSearchResult extends Equatable {
  const SmartSearchResult({
    required this.intent,
    required this.filters,
    required this.draft,
    required this.results,
    this.followUpQuestion,
    this.missing = const [],
    this.remainingToday,
  });

  final SmartSearchIntent intent;

  /// Non-null when the AI needs one more detail (the item / its category).
  final String? followUpQuestion;

  /// What is still unknown: `item`, `category`, `city`, `date`, `place`.
  final List<String> missing;
  final SmartSearchFilters filters;
  final SmartReportDraft draft;
  final List<ReportEntity> results;

  /// Smart searches left today (daily limit 20).
  final int? remainingToday;

  SmartSearchResult copyWith({
    SmartSearchFilters? filters,
    List<ReportEntity>? results,
    bool clearFollowUp = false,
  }) {
    return SmartSearchResult(
      intent: intent,
      followUpQuestion: clearFollowUp ? null : followUpQuestion,
      missing: missing,
      filters: filters ?? this.filters,
      draft: draft,
      results: results ?? this.results,
      remainingToday: remainingToday,
    );
  }

  @override
  List<Object?> get props =>
      [intent, followUpQuestion, missing, filters, draft, results, remainingToday];
}
