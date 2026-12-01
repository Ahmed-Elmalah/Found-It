import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:found_it/core/router/app_routes.dart';
import 'package:found_it/features/reports/domain/entities/create_report_prefill.dart';
import 'package:found_it/core/widgets/error_banner.dart';
import 'package:found_it/features/reports/data/services/photo_picker_service.dart';
import 'package:found_it/features/reports/domain/entities/area_entity.dart';
import 'package:found_it/features/reports/domain/entities/category_entity.dart';
import 'package:found_it/features/reports/domain/entities/create_report_params.dart';
import 'package:found_it/features/reports/domain/entities/manual_match_result_entity.dart';
import 'package:found_it/features/reports/domain/entities/report_counts_entity.dart';
import 'package:found_it/features/reports/domain/entities/report_details_entity.dart';
import 'package:found_it/features/reports/domain/entities/report_entity.dart';
import 'package:found_it/features/reports/domain/entities/report_failure.dart';
import 'package:found_it/features/reports/domain/entities/report_image.dart';
import 'package:found_it/features/reports/domain/repositories/reports_repository.dart';
import 'package:found_it/features/reports/domain/use_cases/create_report_use_case.dart';
import 'package:found_it/features/reports/domain/use_cases/get_categories_use_case.dart';
import 'package:found_it/features/reports/domain/use_cases/get_city_areas_use_case.dart';
import 'package:found_it/features/reports/domain/use_cases/get_selected_city_id_use_case.dart';
import 'package:found_it/features/reports/view/cubit/create_report_cubit.dart';
import 'package:found_it/features/reports/view/ui/create_report_screen.dart';
import 'package:found_it/features/reports/view/ui/report_created_screen.dart';
import 'package:found_it/features/reports/view/ui/widgets/verification_questions_form.dart';

import '../../../../helpers/test_app.dart';

class _FakeReportsRepository implements ReportsRepository {
  final List<CategoryEntity> categories = const [
    CategoryEntity(id: 'cat_1', nameEn: 'Wallet', nameAr: 'محفظة', icon: 'wallet'),
  ];
  final List<AreaEntity> areas = const [
    AreaEntity(id: 'area_1', cityId: 'city_cairo', nameEn: 'Zamalek', nameAr: 'الزمالك'),
  ];
  final String cityId = 'city_cairo';
  final String returnedRefCode = '#RPT-1001';
  final bool shouldFail;
  CreateReportParams? lastCreatedParams;

  _FakeReportsRepository({this.shouldFail = false});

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
    if (shouldFail) throw const ReportFailure(ReportFailureType.invalidData);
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

Future<CreateReportCubit> _pump(
  WidgetTester tester, {
  _FakePhotoPickerService? photoPicker,
  _FakeReportsRepository? repository,
  String initialLocation = AppRoutes.createReport,
  bool dark = false,
  bool rtl = false,
  CreateReportPrefill? prefill,
}) async {
  final repo = repository ?? _FakeReportsRepository();
  final picker = photoPicker ?? _FakePhotoPickerService();
  final cubit = CreateReportCubit(
    getCategories: GetCategoriesUseCase(repo),
    getCityAreas: GetCityAreasUseCase(repo),
    getSelectedCityId: GetSelectedCityIdUseCase(repo),
    createReport: CreateReportUseCase(repo),
    photoPicker: picker,
  );
  addTearDown(cubit.close);

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.createReport,
        builder: (_, _) => BlocProvider.value(
          value: cubit,
          child: CreateReportScreen(prefill: prefill),
        ),
      ),
      GoRoute(
        path: AppRoutes.reportCreated,
        redirect: (context, state) {
          final extra = state.extra;
          if (extra is! String || extra.isEmpty) {
            return AppRoutes.home;
          }
          return null;
        },
        builder: (_, state) {
          final id = state.extra! as String;
          return ReportCreatedScreen(referenceId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, _) => const Scaffold(body: Text('HOME PAGE')),
      ),
    ],
  );

  await pumpTestRouterApp(tester, router, dark: dark, rtl: rtl);
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  testWidgets('initial render (P23) displays all fields and labels', (tester) async {
    await _pump(tester);

    expect(find.text('Create report'), findsOneWidget);
    expect(find.text('Lost'), findsOneWidget);
    expect(find.text('Found'), findsOneWidget);
    expect(find.textContaining('Item title'), findsOneWidget);
    expect(find.textContaining('Category'), findsOneWidget);
    expect(find.textContaining('Location (district)'), findsOneWidget);
    expect(find.text('Date'), findsOneWidget);
    expect(find.textContaining('Photos'), findsOneWidget);
    expect(find.text('Submit report'), findsOneWidget);
    expect(find.byType(ErrorBanner), findsNothing);
  });

  testWidgets('submitting empty form displays Required Fields banner (P25)', (tester) async {
    await _pump(tester);

    // Tap submit button
    await tester.tap(find.text('Submit report'));
    await tester.pumpAndSettle();

    // Banner is visible
    expect(find.byType(ErrorBanner), findsOneWidget);
    expect(find.textContaining('Required Fields:'), findsOneWidget);
    expect(find.textContaining('Title, category, and location are required.'), findsOneWidget);
  });

  testWidgets('picking invalid photo shows Invalid File banner (P26)', (tester) async {
    final picker = _FakePhotoPickerService();
    picker.photoToReturn = ReportImage(
      name: 'bad_image.webp',
      bytes: Uint8List.fromList([1, 2, 3]),
    );

    final cubit = await _pump(tester, photoPicker: picker);

    // Pick photo
    await cubit.pickPhoto(ImageSource.gallery);
    await tester.pumpAndSettle();

    // Banner should be Invalid File
    expect(find.byType(ErrorBanner), findsOneWidget);
    expect(find.textContaining('Invalid File:'), findsOneWidget);
    expect(find.text('Rejected'), findsOneWidget);
  });

  testWidgets('successful submission navigates to ReportCreatedScreen (P27)', (tester) async {
    final picker = _FakePhotoPickerService();
    final cubit = await _pump(tester, photoPicker: picker);

    await cubit.loadInitialData();
    cubit.updateTitle('MacBook Air M2');
    cubit.selectCategory('cat_1');
    cubit.selectDistrict('area_1');

    picker.photoToReturn = ReportImage(
      name: 'photo.jpg',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    await cubit.pickPhoto(ImageSource.gallery);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Submit report'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Report Created Successfully!'), findsOneWidget);
    expect(find.textContaining('#RPT-1001'), findsOneWidget);
    expect(find.text('View my report'), findsOneWidget);
    expect(find.text('Back to home'), findsOneWidget);
  });

  testWidgets('initialDataFailure shows translated ErrorBanner and retry button', (tester) async {
    final failingRepo = _FakeReportsRepository(shouldFail: true);
    await _pump(tester, repository: failingRepo);

    expect(find.byType(ErrorBanner), findsOneWidget);
    expect(find.textContaining('Connection error:'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('reportCreated route redirects to home if extra is missing', (tester) async {
    await _pump(tester, initialLocation: AppRoutes.reportCreated);

    expect(find.text('HOME PAGE'), findsOneWidget);
  });

  testWidgets('toggling to found displays VerificationQuestionsForm', (tester) async {
    await _pump(tester);

    expect(find.byType(VerificationQuestionsForm), findsNothing);

    await tester.tap(find.text('Found'));
    await tester.pumpAndSettle();

    expect(find.byType(VerificationQuestionsForm), findsOneWidget);
  });

  testWidgets('description field is optional and sent trimmed when filled', (tester) async {
    final repo = _FakeReportsRepository();
    final picker = _FakePhotoPickerService();
    final cubit = await _pump(tester, repository: repo, photoPicker: picker);

    expect(find.text('Description'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('create_report_description')),
        matching: find.byType(EditableText),
      ),
      '  Black leather with gold buckle  ',
    );
    cubit.updateTitle('Leather Wallet');
    cubit.selectCategory('cat_1');
    cubit.selectDistrict('area_1');
    picker.photoToReturn = ReportImage(
      name: 'wallet.jpg',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    await cubit.pickPhoto(ImageSource.gallery);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Submit report'));
    await tester.pumpAndSettle();

    expect(repo.lastCreatedParams?.description, 'Black leather with gold buckle');
  });

  testWidgets('leaving empty form exits immediately without discard dialog', (tester) async {
    await _pump(tester);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Discard this report?'), findsNothing);
    expect(find.text('HOME PAGE'), findsOneWidget);
  });

  testWidgets('leaving dirty form via close button or system back shows discard dialog', (tester) async {
    final repo = _FakeReportsRepository();
    final cubit = CreateReportCubit(
      getCategories: GetCategoriesUseCase(repo),
      getCityAreas: GetCityAreasUseCase(repo),
      getSelectedCityId: GetSelectedCityIdUseCase(repo),
      createReport: CreateReportUseCase(repo),
      photoPicker: _FakePhotoPickerService(),
    );
    addTearDown(cubit.close);

    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => context.push(AppRoutes.createReport),
                child: const Text('OPEN_CREATE'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.createReport,
          builder: (_, _) => BlocProvider.value(
            value: cubit,
            child: const CreateReportScreen(),
          ),
        ),
      ],
    );

    await pumpTestRouterApp(tester, router);
    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN_CREATE'));
    await tester.pumpAndSettle();

    // Make form dirty
    cubit.updateTitle('Lost Keys');
    await tester.pumpAndSettle();

    // 1. System back -> shows discard dialog -> Keep editing stays on screen
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Discard this report?'), findsOneWidget);
    expect(find.text('Your changes will be lost.'), findsOneWidget);

    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Create report'), findsOneWidget);

    // 2. AppBar close button -> shows discard dialog -> Discard exits
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Discard this report?'), findsOneWidget);

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(find.text('OPEN_CREATE'), findsOneWidget);
  });

  testWidgets('Lost: photos are optional (hint, no *); Found: required', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.byKey(const ValueKey('photos_optional_hint')), findsOneWidget);
    expect(
      find.text('Optional for lost items, but a photo helps people recognize it.'),
      findsOneWidget,
    );

    expect(
      find.text('JPG or PNG, up to 10 MB each. Up to 4 photos.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Found'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('photos_optional_hint')), findsNothing);
    expect(
      find.text('JPG or PNG, up to 10 MB each. Add 1 to 4 photos.'),
      findsOneWidget,
    );
  });

  testWidgets('opened from AI Smart Search: note + fields filled in', (
    tester,
  ) async {
    await _pump(
      tester,
      prefill: CreateReportPrefill(
        isLost: true,
        title: 'Black wallet',
        description: 'Lost near the metro',
        privateDetails: '200 EGP inside',
        itemDate: DateTime.now(),
      ),
    );

    expect(
      find.byKey(const ValueKey('create_report_prefilled_note')),
      findsOneWidget,
    );
    expect(
      find.text('Filled in from your description. Check it before you submit.'),
      findsOneWidget,
    );
    expect(find.text('Black wallet'), findsOneWidget);
    expect(find.text('Lost near the metro'), findsOneWidget);
    expect(find.text('200 EGP inside'), findsOneWidget);
  });

  testWidgets('a prefilled form asks before discarding', (tester) async {
    await _pump(
      tester,
      prefill: const CreateReportPrefill(isLost: true, title: 'Black wallet'),
    );

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Discard this report?'), findsOneWidget);
  });
}
