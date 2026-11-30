import 'package:equatable/equatable.dart';

import 'package:found_it/features/explore/domain/area_entity.dart';
import 'package:found_it/features/explore/domain/category_entity.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_entities.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_failure.dart';

enum SmartSearchStatus {
  /// Waiting for the description.
  idle,

  /// The AI is reading the description (or an answer).
  analyzing,

  /// [SmartSearchState.result] is on screen.
  results,

  /// A filter chip was removed; searching again (results stay visible).
  refining,

  /// Analyzing failed; see [SmartSearchState.failure].
  failure,
}

class SmartSearchState extends Equatable {
  const SmartSearchState({
    this.status = SmartSearchStatus.idle,
    this.cityId,
    this.text = '',
    this.answers = const [],
    this.result,
    this.failure,
    this.categories = const [],
    this.areas = const [],
  });

  final SmartSearchStatus status;

  /// The city of the search (the user's city from Explore).
  final String? cityId;

  /// The last description that was sent.
  final String text;

  /// Follow-up answers sent so far (max [maxFollowUps]).
  final List<FollowUpAnswer> answers;
  final SmartSearchResult? result;

  /// The last error. With [SmartSearchStatus.results] it is a failed chip
  /// edit (shown once as a SnackBar, the old results stay).
  final SmartSearchFailure? failure;

  /// For the chip labels.
  final List<CategoryEntity> categories;
  final List<AreaEntity> areas;

  static const maxFollowUps = 2;

  bool get isBusy =>
      status == SmartSearchStatus.analyzing || status == SmartSearchStatus.refining;

  /// The AI question waiting for an answer, if any.
  String? get pendingQuestion =>
      status == SmartSearchStatus.results && answers.length < maxFollowUps
          ? result?.followUpQuestion
          : null;

  CategoryEntity? categoryById(String? id) {
    if (id == null) return null;
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  AreaEntity? areaById(String id) {
    for (final a in areas) {
      if (a.id == id) return a;
    }
    return null;
  }

  SmartSearchState copyWith({
    SmartSearchStatus? status,
    String? cityId,
    String? text,
    List<FollowUpAnswer>? answers,
    SmartSearchResult? result,
    SmartSearchFailure? failure,
    bool clearFailure = false,
    bool clearResult = false,
    List<CategoryEntity>? categories,
    List<AreaEntity>? areas,
  }) {
    return SmartSearchState(
      status: status ?? this.status,
      cityId: cityId ?? this.cityId,
      text: text ?? this.text,
      answers: answers ?? this.answers,
      result: clearResult ? null : (result ?? this.result),
      failure: clearFailure ? null : (failure ?? this.failure),
      categories: categories ?? this.categories,
      areas: areas ?? this.areas,
    );
  }

  @override
  List<Object?> get props =>
      [status, cityId, text, answers, result, failure, categories, areas];
}
