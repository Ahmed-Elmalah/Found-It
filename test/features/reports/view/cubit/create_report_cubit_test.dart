import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:found_it/core/constants/app_limits.dart';
import 'package:found_it/features/reports/data/services/photo_picker_service.dart';
import 'package:found_it/features/reports/domain/entities/area_entity.dart';
import 'package:found_it/features/reports/domain/entities/category_entity.dart';
import 'package:found_it/features/reports/domain/entities/create_report_params.dart';
import 'package:found_it/features/reports/domain/entities/create_report_prefill.dart';
import 'package:found_it/features/reports/domain/entities/manual_match_result_entity.dart';
import 'package:found_it/features/reports/domain/entities/report_counts_entity.dart';
import 'package:found_it/features/reports/domain/entities/report_details_entity.dart';
import 'package:found_it/features/reports/domain/entities/report_entity.dart';
import 'package:found_it/features/reports/domain/entities/report_failure.dart';
import 'package:found_it/features/reports/domain/entities/report_field_error.dart';
import 'package:found_it/features/reports/domain/entities/report_image.dart';
import 'package:found_it/features/reports/domain/repositories/reports_repository.dart';
import 'package:found_it/features/reports/domain/use_cases/create_report_use_case.dart';
import 'package:found_it/features/reports/domain/use_cases/get_categories_use_case.dart';
import 'package:found_it/features/reports/domain/use_cases/get_city_areas_use_case.dart';
import 'package:found_it/features/reports/domain/use_cases/get_selected_city_id_use_case.dart';
import 'package:found_it/features/reports/view/cubit/create_report_cubit.dart';
import 'package:found_it/features/reports/view/cubit/create_report_state.dart';
import 'package:found_it/features/reports/view/ui/widgets/verification_questions_form.dart';

class _FakeReportsRepository implements ReportsRepository {
  final List<CategoryEntity> categories = const [
    CategoryEntity(id: 'cat_1', nameEn: 'Wallet', nameAr: 'محفظة', icon: 'wallet'),
  ];
  final List<AreaEntity> areas = const [
    AreaEntity(id: 'area_1', cityId: 'city_cairo', nameEn: 'Zamalek', nameAr: 'الزمالك'),
  ];
  final String cityId = 'city_cairo';
  final String returnedRefCode = 'RPT-1001';
  bool shouldFail;
  final bool failOnCreate;

  CreateReportParams? lastCreatedParams;

  _FakeReportsRepository({
    this.shouldFail = false,
    this.failOnCreate = false,
  });

  @override
  Future<List<CategoryEntity>> getCategories() async {
    if (shouldFail) throw const ReportFailure(ReportFailureType.network);
    return categories;
  }

  @override
  Future<List<AreaEntity>> getCityAreas({required String cityId, required String lang}) async {
    if (shouldFail) throw const ReportFailure(ReportFailureType.network);
    return areas;
  }

  @override
  Future<String> getSelectedCityId() async {
    if (shouldFail) throw const ReportFailure(ReportFailureType.network);
    return cityId;
  }

  @override
  Future<String> createReport(CreateReportParams params) async {
    if (shouldFail || failOnCreate) throw const ReportFailure(ReportFailureType.invalidData);
    lastCreatedParams = params;
    return returnedRefCode;
  }

  @override
  Future<List<ReportEntity>> getMyReports({String? status}) async => const [];

  @override
  Future<ReportCountsEntity> getMyReportsCounts() async =>
      const ReportCountsEntity.empty();

  @override
  Future<void> softDeleteReport(String reportId) async {}

  @override
  Future<ReportEntity> updateReport({
    required String reportId,
    String? title,
    String? description,
    String? type,
    String? categoryId,
    String? areaId,
    DateTime? itemDate,
    String? privateDetails,
    List<Map<String, dynamic>>? questions,
  }) async =>
      throw UnimplementedError();

  @override
  Future<ReportDetailsEntity> getReportDetails(String reportId) =>
      throw UnimplementedError();

  @override
  Future<ManualMatchResultEntity> createManualMatch(String reportId) =>
      throw UnimplementedError();
}

class _FakePhotoPickerService implements PhotoPickerService {
  ReportImage? photoToReturn;

  @override
  Future<ReportImage?> pickImage({required ImageSource source}) async => photoToReturn;
}

void main() {
  late _FakeReportsRepository repo;
  late _FakePhotoPickerService picker;
  late CreateReportCubit cubit;

  setUp(() {
    repo = _FakeReportsRepository();
    picker = _FakePhotoPickerService();
    cubit = CreateReportCubit(
      getCategories: GetCategoriesUseCase(repo),
      getCityAreas: GetCityAreasUseCase(repo),
      getSelectedCityId: GetSelectedCityIdUseCase(repo),
      createReport: CreateReportUseCase(repo),
      photoPicker: picker,
    );
  });

  tearDown(() {
    cubit.close();
  });

  test('loadInitialData populates categories, areas, and cityId', () async {
    await cubit.loadInitialData();

    expect(cubit.state, isA<CreateReportFormState>());
    final form = cubit.state as CreateReportFormState;
    expect(form.categories.length, 1);
    expect(form.areas.length, 1);
    expect(form.cityId, 'city_cairo');
    expect(form.isLoadingData, false);
    expect(form.initialDataFailure, isNull);
  });

  test('loadInitialData handles failure', () async {
    final failingRepo = _FakeReportsRepository(shouldFail: true);
    final failCubit = CreateReportCubit(
      getCategories: GetCategoriesUseCase(failingRepo),
      getCityAreas: GetCityAreasUseCase(failingRepo),
      getSelectedCityId: GetSelectedCityIdUseCase(failingRepo),
      createReport: CreateReportUseCase(failingRepo),
      photoPicker: picker,
    );

    await failCubit.loadInitialData();

    final form = failCubit.state as CreateReportFormState;
    expect(form.isLoadingData, false);
    expect(form.initialDataFailure, ReportFailureType.network);

    await failCubit.close();
  });

  test('toggleReportType switches between lost and found', () {
    cubit.toggleReportType(false);
    expect((cubit.state as CreateReportFormState).isLost, false);

    cubit.toggleReportType(true);
    expect((cubit.state as CreateReportFormState).isLost, true);
  });

  test('validation emits errors when required fields are missing', () async {
    await cubit.submit();

    final form = cubit.state as CreateReportFormState;
    expect(form.errors['title'], ReportFieldError.required);
    expect(form.errors['category'], ReportFieldError.required);
    expect(form.errors['district'], ReportFieldError.required);
    // Lost (the default): a photo is optional.
    expect(form.errors.containsKey('photos'), isFalse);
  });

  group('photos: required for Found, optional for Lost', () {
    Future<void> fillValidForm() async {
      await cubit.loadInitialData();
      cubit
        ..updateTitle('Brown Leather Wallet')
        ..selectCategory('cat_1')
        ..selectDistrict('area_1');
    }

    test('a Lost report with no photo is submitted with an empty list',
        () async {
      await fillValidForm();

      await cubit.submit();

      expect(cubit.state, isA<CreateReportSuccess>());
      expect(repo.lastCreatedParams?.type, 'lost');
      expect(repo.lastCreatedParams?.images, isEmpty);
    });

    test('a Found report with no photo shows the photos error', () async {
      await fillValidForm();
      cubit.toggleReportType(false);

      await cubit.submit();

      final form = cubit.state as CreateReportFormState;
      expect(form.errors['photos'], ReportFieldError.required);
      expect(repo.lastCreatedParams, isNull);
    });

    test('switching from Found to Lost clears the photos error', () async {
      await fillValidForm();
      cubit.toggleReportType(false);
      await cubit.submit();
      expect(
        (cubit.state as CreateReportFormState).errors['photos'],
        ReportFieldError.required,
      );

      cubit.toggleReportType(true);

      final form = cubit.state as CreateReportFormState;
      expect(form.errors.containsKey('photos'), isFalse);
      expect(form.errors.containsKey('title'), isFalse);
    });
  });

  group('prefill from AI Smart Search', () {
    test('fills text, type, date, and the category / area that exist',
        () async {
      await cubit.loadInitialData(
        prefill: CreateReportPrefill(
          isLost: true,
          title: '  Black wallet  ',
          description: 'Lost near the metro',
          privateDetails: '200 EGP inside',
          categoryId: 'cat_1',
          areaId: 'area_1',
          itemDate: DateTime(2026, 11, 25),
        ),
      );

      final form = cubit.state as CreateReportFormState;
      expect(form.isLost, isTrue);
      expect(form.title, 'Black wallet');
      expect(form.description, 'Lost near the metro');
      expect(form.privateDetails, '200 EGP inside');
      expect(form.categoryId, 'cat_1');
      expect(form.areaId, 'area_1');
      expect(form.date, DateTime(2026, 11, 25));

      await cubit.submit();
      expect(cubit.state, isA<CreateReportSuccess>());
      expect(repo.lastCreatedParams?.privateDetails, '200 EGP inside');
    });

    test('ignores a category / area id that is not in the loaded lists',
        () async {
      await cubit.loadInitialData(
        prefill: const CreateReportPrefill(
          isLost: true,
          title: 'Keys',
          categoryId: 'deleted-category',
          areaId: 'other-city-area',
        ),
      );

      final form = cubit.state as CreateReportFormState;
      expect(form.title, 'Keys');
      expect(form.categoryId, isNull);
      expect(form.areaId, isNull);
    });

    test('a Found prefill starts with one empty question to fill', () async {
      await cubit.loadInitialData(
        prefill: const CreateReportPrefill(isLost: false, title: 'Phone'),
      );

      final form = cubit.state as CreateReportFormState;
      expect(form.isLost, isFalse);
      expect(form.questions, hasLength(1));
    });

    test('loading fails: text is kept, category / area applied on Retry',
        () async {
      final flaky = _FakeReportsRepository(shouldFail: true);
      final flakyCubit = CreateReportCubit(
        getCategories: GetCategoriesUseCase(flaky),
        getCityAreas: GetCityAreasUseCase(flaky),
        getSelectedCityId: GetSelectedCityIdUseCase(flaky),
        createReport: CreateReportUseCase(flaky),
        photoPicker: picker,
      );
      addTearDown(flakyCubit.close);

      await flakyCubit.loadInitialData(
        prefill: const CreateReportPrefill(
          isLost: true,
          title: 'Keys',
          categoryId: 'cat_1',
          areaId: 'area_1',
        ),
      );
      var form = flakyCubit.state as CreateReportFormState;
      expect(form.initialDataFailure, isNotNull);
      expect(form.title, 'Keys');

      flaky.shouldFail = false;
      await flakyCubit.loadInitialData();

      form = flakyCubit.state as CreateReportFormState;
      expect(form.categoryId, 'cat_1');
      expect(form.areaId, 'area_1');
      expect(form.title, 'Keys');
    });
  });

  test('CreateReportPrefill.normalized cuts long text and keeps the date '
      'inside the picker range', () {
    final now = DateTime(2026, 12, 1);
    final p = CreateReportPrefill(
      isLost: true,
      title: 'x' * 80,
      description: 'd' * 1200,
      privateDetails: 'p' * 600,
      itemDate: DateTime(2027, 1, 5),
    ).normalized(now: now);

    expect(p.title.length, AppLimits.reportTitleMaxLength);
    expect(p.description.length, AppLimits.reportDescriptionMaxLength);
    expect(p.privateDetails.length, AppLimits.reportPrivateDetailsMaxLength);
    expect(p.itemDate, now);

    final old = CreateReportPrefill(
      isLost: true,
      itemDate: DateTime(2020, 1, 1),
    ).normalized(now: now);
    expect(old.itemDate, DateTime(2025));
  });

  test('validates title length constraints', () async {
    // Too short (< 3 chars)
    cubit.updateTitle('ab');
    await cubit.submit();
    expect((cubit.state as CreateReportFormState).errors['title'], ReportFieldError.tooShort);

    // Too long (> 50 chars)
    cubit.updateTitle('a' * 51);
    await cubit.submit();
    expect((cubit.state as CreateReportFormState).errors['title'], ReportFieldError.tooLong);

    // Valid title
    cubit.updateTitle('Black Leather Wallet');
    expect((cubit.state as CreateReportFormState).errors.containsKey('title'), false);
  });

  test('photo picking accepts valid JPG and PNG', () async {
    picker.photoToReturn = ReportImage(
      name: 'photo.jpg',
      bytes: Uint8List.fromList([1, 2, 3]),
    );

    await cubit.pickPhoto(ImageSource.gallery);

    final form = cubit.state as CreateReportFormState;
    expect(form.photos.length, 1);
    expect(form.rejectedPhotoIndices.isEmpty, true);
    expect(form.hasInvalidFile, false);
  });

  test('photo picking marks invalid extension as rejected', () async {
    picker.photoToReturn = ReportImage(
      name: 'photo.webp',
      bytes: Uint8List.fromList([1, 2, 3]),
    );

    await cubit.pickPhoto(ImageSource.gallery);

    final form = cubit.state as CreateReportFormState;
    expect(form.photos.length, 1);
    expect(form.rejectedPhotoIndices.contains(0), true);
    expect(form.hasInvalidFile, true);
  });

  test('removing photo updates photo list and rejected indices', () async {
    picker.photoToReturn = ReportImage(
      name: 'photo.webp',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    await cubit.pickPhoto(ImageSource.gallery);

    cubit.removePhoto(0);

    final form = cubit.state as CreateReportFormState;
    expect(form.photos.isEmpty, true);
    expect(form.rejectedPhotoIndices.isEmpty, true);
    expect(form.hasInvalidFile, false);
  });

  test('submit with valid form creates report and emits CreateReportSuccess', () async {
    await cubit.loadInitialData();

    cubit.updateTitle('Brown Leather Wallet');
    cubit.selectCategory('cat_1');
    cubit.selectDistrict('area_1');

    picker.photoToReturn = ReportImage(
      name: 'wallet.png',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    await cubit.pickPhoto(ImageSource.gallery);

    await cubit.submit();

    expect(cubit.state, isA<CreateReportSuccess>());
    final success = cubit.state as CreateReportSuccess;
    expect(success.referenceId, 'RPT-1001');
    expect(repo.lastCreatedParams?.title, 'Brown Leather Wallet');
  });

  test('submit failure emits submitFailure in form state', () async {
    final failingRepo = _FakeReportsRepository(failOnCreate: true);
    final failCubit = CreateReportCubit(
      getCategories: GetCategoriesUseCase(failingRepo),
      getCityAreas: GetCityAreasUseCase(failingRepo),
      getSelectedCityId: GetSelectedCityIdUseCase(failingRepo),
      createReport: CreateReportUseCase(failingRepo),
      photoPicker: picker,
    );

    failCubit.updateTitle('Valid Title');
    failCubit.selectCategory('cat_1');
    failCubit.selectDistrict('area_1');

    picker.photoToReturn = ReportImage(
      name: 'test.jpg',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    await failCubit.pickPhoto(ImageSource.gallery);

    await failCubit.submit();

    final form = failCubit.state as CreateReportFormState;
    expect(form.submitFailure, ReportFailureType.invalidData);
    expect(form.isSubmitting, false);

    await failCubit.close();
  });

  test('toggleReportType to found initializes draft question if empty', () {
    cubit.toggleReportType(false);
    final form = cubit.state as CreateReportFormState;
    expect(form.isLost, false);
    expect(form.questions.length, 1);
  });

  test('submitting found report without questions or invalid questions sets questionsError', () async {
    await cubit.loadInitialData();
    cubit.toggleReportType(false);
    cubit.updateTitle('Found Blue Keyring');
    cubit.selectCategory('cat_1');
    cubit.selectDistrict('area_1');
    picker.photoToReturn = ReportImage(
      name: 'key.png',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    await cubit.pickPhoto(ImageSource.gallery);

    // Initial draft has empty question and empty wrong answers
    await cubit.submit();
    var form = cubit.state as CreateReportFormState;
    expect(form.questionsError, isNotNull);

    // Empty questions list
    cubit.updateQuestions([]);
    await cubit.submit();
    form = cubit.state as CreateReportFormState;
    expect(form.questionsError, isNotNull);
  });

  test('submitting found report with valid questions succeeds and passes questions', () async {
    await cubit.loadInitialData();
    cubit.toggleReportType(false);
    cubit.updateTitle('Found Blue Keyring');
    cubit.selectCategory('cat_1');
    cubit.selectDistrict('area_1');
    picker.photoToReturn = ReportImage(
      name: 'key.png',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    await cubit.pickPhoto(ImageSource.gallery);

    cubit.updateQuestions([
      QuestionDraft(
        question: 'What color is the keychain?',
        correct: 'Blue',
        wrong: ['Red', 'Green'],
      ),
    ]);

    await cubit.submit();
    expect(cubit.state, isA<CreateReportSuccess>());
    expect(repo.lastCreatedParams?.questions, isNotNull);
    expect(repo.lastCreatedParams!.questions!.length, 1);
    expect(repo.lastCreatedParams!.questions!.first['question'], 'What color is the keychain?');
    expect(repo.lastCreatedParams!.questions!.first['correct'], 'Blue');
    expect(repo.lastCreatedParams!.questions!.first['wrong'], ['Red', 'Green']);
  });

  test('updateDescription trims non-empty description and sends null when empty/whitespace', () async {
    await cubit.loadInitialData();

    cubit.updateTitle('Brown Leather Wallet');
    cubit.updateDescription('   With silver zipper inside   ');
    cubit.selectCategory('cat_1');
    cubit.selectDistrict('area_1');
    picker.photoToReturn = ReportImage(
      name: 'wallet.png',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    await cubit.pickPhoto(ImageSource.gallery);

    await cubit.submit();
    expect(cubit.state, isA<CreateReportSuccess>());
    expect(repo.lastCreatedParams?.description, 'With silver zipper inside');

    // Empty / whitespace-only description sends null
    final repo2 = _FakeReportsRepository();
    final cubit2 = CreateReportCubit(
      getCategories: GetCategoriesUseCase(repo2),
      getCityAreas: GetCityAreasUseCase(repo2),
      getSelectedCityId: GetSelectedCityIdUseCase(repo2),
      createReport: CreateReportUseCase(repo2),
      photoPicker: picker,
    );
    addTearDown(cubit2.close);

    await cubit2.loadInitialData();
    cubit2.updateTitle('Brown Leather Wallet');
    cubit2.updateDescription('    ');
    cubit2.selectCategory('cat_1');
    cubit2.selectDistrict('area_1');
    await cubit2.pickPhoto(ImageSource.gallery);

    await cubit2.submit();
    expect(cubit2.state, isA<CreateReportSuccess>());
    expect(repo2.lastCreatedParams?.description, isNull);
  });
}
