import 'package:equatable/equatable.dart';

import 'package:found_it/core/constants/app_limits.dart';

/// Values to open Create Report with, e.g. the report the AI Smart Search
/// wrote from the user's description ("Report it as Lost").
///
/// Everything is a suggestion: the user can still change any field, and ids
/// that don't exist in the loaded categories / areas are ignored.
class CreateReportPrefill extends Equatable {
  const CreateReportPrefill({
    required this.isLost,
    this.title = '',
    this.description = '',
    this.privateDetails = '',
    this.categoryId,
    this.areaId,
    this.itemDate,
  });

  final bool isLost;
  final String title;
  final String description;
  final String privateDetails;
  final String? categoryId;
  final String? areaId;
  final DateTime? itemDate;

  /// Trimmed and cut to the form limits; the date is kept inside what the
  /// date picker allows (from Jan 1 last year up to [now]).
  CreateReportPrefill normalized({DateTime? now}) {
    final today = now ?? DateTime.now();
    final first = DateTime(today.year - 1);
    var date = itemDate;
    if (date != null) {
      if (date.isAfter(today)) date = today;
      if (date.isBefore(first)) date = first;
    }

    return CreateReportPrefill(
      isLost: isLost,
      title: _cut(title, AppLimits.reportTitleMaxLength),
      description: _cut(description, AppLimits.reportDescriptionMaxLength),
      privateDetails: _cut(
        privateDetails,
        AppLimits.reportPrivateDetailsMaxLength,
      ),
      categoryId: categoryId,
      areaId: areaId,
      itemDate: date,
    );
  }

  static String _cut(String value, int max) {
    final trimmed = value.trim();
    return trimmed.length <= max ? trimmed : trimmed.substring(0, max).trim();
  }

  @override
  List<Object?> get props => [
    isLost,
    title,
    description,
    privateDetails,
    categoryId,
    areaId,
    itemDate,
  ];
}
