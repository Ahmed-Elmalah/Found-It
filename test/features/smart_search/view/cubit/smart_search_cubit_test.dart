import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:found_it/features/explore/domain/get_categories_use_case.dart';
import 'package:found_it/features/explore/domain/get_city_areas_use_case.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_failure.dart';
import 'package:found_it/features/smart_search/domain/use_cases/smart_search_use_cases.dart';
import 'package:found_it/features/smart_search/view/cubit/smart_search_cubit.dart';
import 'package:found_it/features/smart_search/view/cubit/smart_search_state.dart';

import '../../smart_search_fixtures.dart';

void main() {
  late FakeSmartSearchRepository repository;
  late SmartSearchCubit cubit;

  setUp(() async {
    repository = FakeSmartSearchRepository();
    final explore = FakeExploreRepository();
    cubit = SmartSearchCubit(
      analyzeDescription: AnalyzeDescriptionUseCase(repository),
      refineSearch: RefineSmartSearchUseCase(repository),
      getCategories: GetCategoriesUseCase(explore),
      getCityAreas: GetCityAreasUseCase(explore),
    );
    await cubit.init(cityId: cairoId);
  });

  tearDown(() => cubit.close());

  test('init loads the chip names', () {
    expect(cubit.state.cityId, cairoId);
    expect(cubit.state.categoryById(walletsId)?.nameEn, 'Wallets');
    expect(cubit.state.areaById(downtownId)?.nameEn, 'Downtown');
  });

  test('a too short description is ignored', () async {
    await cubit.submit('abc ');
    expect(repository.analyzeCalls, isEmpty);
    expect(cubit.state.status, SmartSearchStatus.idle);
  });

  test('submit -> analyzing -> results, with the city', () async {
    repository.analyzeGate = Completer();
    final future = cubit.submit('  lost a brown wallet in the metro  ');

    expect(cubit.state.status, SmartSearchStatus.analyzing);
    expect(cubit.state.text, 'lost a brown wallet in the metro');

    repository.analyzeGate!.complete(analyzeResult());
    await future;

    expect(cubit.state.status, SmartSearchStatus.results);
    expect(cubit.state.result!.results, hasLength(1));
    expect(repository.analyzeCalls.single.cityId, cairoId);
    expect(repository.analyzeCalls.single.answers, isEmpty);
  });

  test('follow-up: the answer is sent back, max 2 questions', () async {
    repository.onAnalyze = (answers) => analyzeResult(followUp: 'Question ${answers.length + 1}?');

    await cubit.submit('lost my bag');
    expect(cubit.state.pendingQuestion, 'Question 1?');

    await cubit.answerQuestion('black, leather');
    expect(repository.analyzeCalls.last.answers.single.question, 'Question 1?');
    expect(repository.analyzeCalls.last.answers.single.answer, 'black, leather');
    expect(cubit.state.pendingQuestion, 'Question 2?');

    await cubit.answerQuestion('in Maadi');
    expect(repository.analyzeCalls.last.answers, hasLength(2));
    // 2 answers given: no third question even if the server sent one
    expect(cubit.state.pendingQuestion, isNull);

    await cubit.answerQuestion('ignored');
    expect(repository.analyzeCalls, hasLength(3));
  });

  test('skipping the question keeps the results', () async {
    repository.onAnalyze = (_) => analyzeResult(followUp: 'Which color?');
    await cubit.submit('lost my bag');

    cubit.skipQuestion();

    expect(cubit.state.pendingQuestion, isNull);
    expect(cubit.state.result!.results, hasLength(1));
    expect(repository.analyzeCalls, hasLength(1));
  });

  test('removing chips searches again with the edited filters', () async {
    await cubit.submit('lost a brown wallet');
    repository.searchResults = [];

    await cubit.removeArea(maadiId);
    expect(repository.searchCalls.last.areaIds, [downtownId]);
    expect(cubit.state.result!.filters.areaIds, [downtownId]);
    expect(cubit.state.result!.results, isEmpty);

    await cubit.removeCategory();
    expect(repository.searchCalls.last.categoryId, isNull);

    await cubit.removeDate();
    expect(repository.searchCalls.last.dateFrom, isNull);
    expect(cubit.state.status, SmartSearchStatus.results);
    // never counted against the daily limit
    expect(repository.analyzeCalls, hasLength(1));
  });

  test('a failed chip edit keeps the old results and reports once', () async {
    await cubit.submit('lost a brown wallet');
    repository.searchError = const SmartSearchFailure(SmartSearchFailureType.network);

    await cubit.removeDate();

    expect(cubit.state.status, SmartSearchStatus.results);
    expect(cubit.state.result!.filters.dateFrom, '2026-11-25');
    expect(cubit.state.failure!.type, SmartSearchFailureType.network);

    cubit.clearFailure();
    expect(cubit.state.failure, isNull);
  });

  test('analyze failure -> failure state, retry runs it again', () async {
    repository.analyzeError = const SmartSearchFailure(SmartSearchFailureType.aiUnavailable);
    await cubit.submit('lost a brown wallet');

    expect(cubit.state.status, SmartSearchStatus.failure);
    expect(cubit.state.failure!.type, SmartSearchFailureType.aiUnavailable);
    expect(cubit.state.result, isNull);

    repository.analyzeError = null;
    await cubit.retry();
    expect(cubit.state.status, SmartSearchStatus.results);
    expect(repository.analyzeCalls, hasLength(2));
  });

  test('an unknown error becomes a typed failure', () async {
    repository.analyzeError = StateError('boom');
    await cubit.submit('lost a brown wallet');
    expect(cubit.state.failure!.type, SmartSearchFailureType.unknown);
  });

  test('start over clears the search but keeps the chip names', () async {
    await cubit.submit('lost a brown wallet');
    cubit.startOver();

    expect(cubit.state.status, SmartSearchStatus.idle);
    expect(cubit.state.result, isNull);
    expect(cubit.state.text, isEmpty);
    expect(cubit.state.categories, isNotEmpty);
    expect(cubit.state.cityId, cairoId);
  });
}
