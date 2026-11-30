import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:found_it/features/explore/domain/get_categories_use_case.dart';
import 'package:found_it/features/explore/domain/get_city_areas_use_case.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_entities.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_failure.dart';
import 'package:found_it/features/smart_search/domain/use_cases/smart_search_use_cases.dart';
import 'package:found_it/features/smart_search/view/cubit/smart_search_state.dart';

/// AI Smart Search (Story #7): description -> (follow-up question) -> filters
/// + results -> edit filter chips -> search again.
class SmartSearchCubit extends Cubit<SmartSearchState> {
  SmartSearchCubit({
    required AnalyzeDescriptionUseCase analyzeDescription,
    required RefineSmartSearchUseCase refineSearch,
    required GetCategoriesUseCase getCategories,
    required GetCityAreasUseCase getCityAreas,
  })  : _analyze = analyzeDescription,
        _refine = refineSearch,
        _loadCategories = getCategories,
        _loadAreas = getCityAreas,
        super(const SmartSearchState());

  final AnalyzeDescriptionUseCase _analyze;
  final RefineSmartSearchUseCase _refine;
  final GetCategoriesUseCase _loadCategories;
  final GetCityAreasUseCase _loadAreas;

  /// Only the newest request may update the state.
  int _request = 0;

  static const minTextLength = 5;
  static const maxTextLength = 2000;

  /// Loads the names used by the filter chips. Failures are ignored (the chip
  /// then just isn't shown).
  Future<void> init({required String cityId, String lang = 'en'}) async {
    emit(state.copyWith(cityId: cityId));
    try {
      final categoriesFuture = _loadCategories();
      final areasFuture = _loadAreas(cityId: cityId, lang: lang);
      final categories = await categoriesFuture;
      final areas = await areasFuture;
      if (isClosed) return;
      emit(state.copyWith(categories: categories, areas: areas));
    } catch (_) {
      // chips without names are hidden, the search still works
    }
  }

  /// A new description: forgets the previous answers.
  Future<void> submit(String text) async {
    final trimmed = text.trim();
    if (trimmed.length < minTextLength || state.isBusy) return;
    await _run(text: trimmed, answers: const []);
  }

  /// Answers the AI follow-up question and analyzes again.
  Future<void> answerQuestion(String answer) async {
    final question = state.pendingQuestion;
    final trimmed = answer.trim();
    if (question == null || trimmed.isEmpty || state.isBusy) return;
    await _run(
      text: state.text,
      answers: [...state.answers, FollowUpAnswer(question: question, answer: trimmed)],
    );
  }

  /// Ignores the follow-up question and keeps the current results.
  void skipQuestion() {
    final result = state.result;
    if (result == null || state.isBusy) return;
    emit(state.copyWith(result: result.copyWith(clearFollowUp: true)));
  }

  /// Retries the last analyze after a failure.
  Future<void> retry() async {
    if (state.status != SmartSearchStatus.failure || state.text.isEmpty) return;
    await _run(text: state.text, answers: state.answers);
  }

  /// Back to an empty description.
  void startOver() {
    _request++;
    emit(SmartSearchState(
      cityId: state.cityId,
      categories: state.categories,
      areas: state.areas,
    ));
  }

  Future<void> removeCategory() => _refineWith((f) => f.withoutCategory());

  Future<void> removeArea(String areaId) => _refineWith((f) => f.withoutArea(areaId));

  Future<void> removeDate() => _refineWith((f) => f.withoutDate());

  /// Clears the one-time chip-edit error after the SnackBar was shown.
  void clearFailure() {
    if (state.status == SmartSearchStatus.results && state.failure != null) {
      emit(state.copyWith(clearFailure: true));
    }
  }

  Future<void> _run({
    required String text,
    required List<FollowUpAnswer> answers,
  }) async {
    final request = ++_request;
    emit(state.copyWith(
      status: SmartSearchStatus.analyzing,
      text: text,
      answers: answers,
      clearFailure: true,
    ));

    try {
      final result = await _analyze(text: text, cityId: state.cityId, answers: answers);
      if (isClosed || request != _request) return;
      emit(state.copyWith(status: SmartSearchStatus.results, result: result));
    } catch (error) {
      if (isClosed || request != _request) return;
      emit(state.copyWith(
        status: SmartSearchStatus.failure,
        failure: _toFailure(error),
        clearResult: true,
      ));
    }
  }

  Future<void> _refineWith(SmartSearchFilters Function(SmartSearchFilters) edit) async {
    final current = state.result;
    if (current == null || state.isBusy) return;

    final filters = edit(current.filters);
    if (filters == current.filters) return;

    final request = ++_request;
    emit(state.copyWith(status: SmartSearchStatus.refining, clearFailure: true));

    try {
      final results = await _refine(filters: filters, draft: current.draft);
      if (isClosed || request != _request) return;
      emit(state.copyWith(
        status: SmartSearchStatus.results,
        result: current.copyWith(filters: filters, results: results),
      ));
    } catch (error) {
      if (isClosed || request != _request) return;
      // keep the old chips + results, the screen shows a SnackBar
      emit(state.copyWith(status: SmartSearchStatus.results, failure: _toFailure(error)));
    }
  }

  static SmartSearchFailure _toFailure(Object error) => error is SmartSearchFailure
      ? error
      : const SmartSearchFailure(SmartSearchFailureType.unknown);
}
