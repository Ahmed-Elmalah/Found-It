import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:found_it/core/constants/app_limits.dart';
import 'package:found_it/features/reports/data/services/photo_picker_service.dart';
import 'package:found_it/features/reports/domain/entities/create_report_params.dart';
import 'package:found_it/features/reports/domain/entities/create_report_prefill.dart';
import 'package:found_it/features/reports/domain/entities/report_failure.dart';
import 'package:found_it/features/reports/domain/entities/report_field_error.dart';
import 'package:found_it/features/reports/domain/entities/report_image.dart';
import 'package:found_it/features/reports/domain/use_cases/create_report_use_case.dart';
import 'package:found_it/features/reports/domain/use_cases/get_categories_use_case.dart';
import 'package:found_it/features/reports/domain/use_cases/get_city_areas_use_case.dart';
import 'package:found_it/features/reports/domain/use_cases/get_selected_city_id_use_case.dart';
import 'package:found_it/features/reports/view/cubit/create_report_state.dart';
import 'package:found_it/features/reports/view/ui/widgets/verification_questions_form.dart';

class CreateReportCubit extends Cubit<CreateReportState> {
  final GetCategoriesUseCase getCategories;
  final GetCityAreasUseCase getCityAreas;
  final GetSelectedCityIdUseCase getSelectedCityId;
  final CreateReportUseCase createReport;
  final PhotoPickerService photoPicker;

  CreateReportCubit({
    required this.getCategories,
    required this.getCityAreas,
    required this.getSelectedCityId,
    required this.createReport,
    required this.photoPicker,
  }) : super(const CreateReportInitial());

  CreateReportFormState get _currentForm {
    final s = state;
    if (s is CreateReportFormState) return s;
    return CreateReportFormState(
      isLost: true,
      title: '',
      date: DateTime.now(),
      photos: const [],
      rejectedPhotoIndices: const {},
      errors: const {},
    );
  }

  /// Category / area from a [CreateReportPrefill], applied once the lists
  /// are loaded (kept for a Retry if loading fails).
  String? _pendingCategoryId;
  String? _pendingAreaId;

  /// Loads the categories and the city areas. With [prefill] (AI Smart
  /// Search), the form starts filled in: text fields, type and date right
  /// away, category and area once they are known to exist.
  Future<void> loadInitialData({
    String lang = 'en',
    CreateReportPrefill? prefill,
  }) async {
    if (prefill != null) _applyPrefill(prefill.normalized());

    final form = _currentForm.copyWith(
      isLoadingData: true,
      clearInitialDataFailure: true,
    );
    emit(form);

    try {
      final cityId = await getSelectedCityId();
      final categories = await getCategories();
      final areas = await getCityAreas(cityId: cityId, lang: lang);

      final current = _currentForm;
      final categoryId = _pendingCategoryId != null &&
              categories.any((c) => c.id == _pendingCategoryId)
          ? _pendingCategoryId
          : null;
      final areaId =
          _pendingAreaId != null && areas.any((a) => a.id == _pendingAreaId)
              ? _pendingAreaId
              : null;
      _pendingCategoryId = null;
      _pendingAreaId = null;

      emit(current.copyWith(
        cityId: cityId,
        categories: categories,
        areas: areas,
        categoryId: current.categoryId ?? categoryId,
        areaId: current.areaId ?? areaId,
        isLoadingData: false,
        clearInitialDataFailure: true,
      ));
    } on ReportFailure catch (failure) {
      emit(_currentForm.copyWith(
        isLoadingData: false,
        initialDataFailure: failure.type,
      ));
    } catch (_) {
      emit(_currentForm.copyWith(
        isLoadingData: false,
        initialDataFailure: ReportFailureType.unknown,
      ));
    }
  }

  void _applyPrefill(CreateReportPrefill prefill) {
    _pendingCategoryId = prefill.categoryId;
    _pendingAreaId = prefill.areaId;
    toggleReportType(prefill.isLost);
    emit(_currentForm.copyWith(
      title: prefill.title,
      description: prefill.description.isEmpty ? null : prefill.description,
      privateDetails:
          prefill.privateDetails.isEmpty ? null : prefill.privateDetails,
      date: prefill.itemDate,
    ));
  }

  void toggleReportType(bool isLost) {
    final form = _currentForm;
    final questions = !isLost && form.questions.isEmpty
        ? [QuestionDraft()]
        : form.questions;
    // Photos are optional for Lost reports: switching to Lost clears the
    // "add a photo" error.
    final errors = isLost
        ? (Map<String, ReportFieldError>.from(form.errors)..remove('photos'))
        : form.errors;
    emit(form.copyWith(
      isLost: isLost,
      questions: questions,
      errors: errors,
      clearQuestionsError: true,
    ));
  }

  void updateQuestions(List<QuestionDraft> questions) {
    emit(_currentForm.copyWith(
      questions: questions,
      clearQuestionsError: true,
    ));
  }

  void updateTitle(String value) {
    final form = _currentForm;
    final errors = Map<String, ReportFieldError>.from(form.errors)
      ..remove('title');
    emit(form.copyWith(
      title: value,
      errors: errors,
      clearSubmitFailure: true,
    ));
  }

  void updateDescription(String value) {
    emit(_currentForm.copyWith(description: value));
  }

  void updatePrivateDetails(String value) {
    emit(_currentForm.copyWith(privateDetails: value));
  }

  void selectCategory(String categoryId) {
    final form = _currentForm;
    final errors = Map<String, ReportFieldError>.from(form.errors)
      ..remove('category');
    emit(form.copyWith(
      categoryId: categoryId,
      errors: errors,
      clearSubmitFailure: true,
    ));
  }

  void selectDistrict(String areaId) {
    final form = _currentForm;
    final errors = Map<String, ReportFieldError>.from(form.errors)
      ..remove('district');
    emit(form.copyWith(
      areaId: areaId,
      errors: errors,
      clearSubmitFailure: true,
    ));
  }

  void selectDate(DateTime value) {
    emit(_currentForm.copyWith(date: value));
  }

  Future<void> pickPhoto(ImageSource source) async {
    final form = _currentForm;
    if (form.photos.length >= AppLimits.reportMaxImages) return;

    final picked = await photoPicker.pickImage(source: source);
    if (picked == null) return;

    final name = picked.name;
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    final bytesCount = picked.bytes.lengthInBytes;

    final validType = AppLimits.allowedImageExtensions.contains(ext);
    final validSize = bytesCount <= AppLimits.maxImageSizeBytes;

    final currentForm = _currentForm;
    final updatedPhotos = List<ReportImage>.from(currentForm.photos)
      ..add(picked);

    if (!validType || !validSize) {
      final updatedRejected = Set<int>.from(currentForm.rejectedPhotoIndices)
        ..add(updatedPhotos.length - 1);
      emit(currentForm.copyWith(
        photos: updatedPhotos,
        rejectedPhotoIndices: updatedRejected,
        hasInvalidFile: true,
        clearSubmitFailure: true,
      ));
    } else {
      final updatedErrors =
          Map<String, ReportFieldError>.from(currentForm.errors)
            ..remove('photos');
      emit(currentForm.copyWith(
        photos: updatedPhotos,
        errors: updatedErrors,
        clearSubmitFailure: true,
      ));
    }
  }

  void removePhoto(int index) {
    final form = _currentForm;
    if (index < 0 || index >= form.photos.length) return;

    final updatedPhotos = List<ReportImage>.from(form.photos)..removeAt(index);
    final updatedRejected = form.rejectedPhotoIndices
        .where((i) => i != index)
        .map((i) => i > index ? i - 1 : i)
        .toSet();

    final updatedErrors = Map<String, ReportFieldError>.from(form.errors)
      ..remove('photos');

    emit(form.copyWith(
      photos: updatedPhotos,
      rejectedPhotoIndices: updatedRejected,
      hasInvalidFile: updatedRejected.isNotEmpty,
      errors: updatedErrors,
      clearSubmitFailure: true,
    ));
  }

  Future<void> submit() async {
    final form = _currentForm;
    final errors = <String, ReportFieldError>{};

    final trimmedTitle = form.title.trim();
    if (trimmedTitle.isEmpty) {
      errors['title'] = ReportFieldError.required;
    } else if (trimmedTitle.length < AppLimits.reportTitleMinLength) {
      errors['title'] = ReportFieldError.tooShort;
    } else if (trimmedTitle.length > AppLimits.reportTitleMaxLength) {
      errors['title'] = ReportFieldError.tooLong;
    }

    if (form.categoryId == null || form.categoryId!.isEmpty) {
      errors['category'] = ReportFieldError.required;
    }

    if (form.areaId == null || form.areaId!.isEmpty) {
      errors['district'] = ReportFieldError.required;
    }

    final validPhotos = form.photos
        .asMap()
        .entries
        .where((e) => !form.rejectedPhotoIndices.contains(e.key))
        .map((e) => e.value)
        .toList();

    // Found: 1–4 photos. Lost: 0–4 (the owner may have no photo of it).
    if (validPhotos.isEmpty && !form.isLost) {
      errors['photos'] = ReportFieldError.required;
    }

    final qError = VerificationQuestionsForm.validateQuestions(
      form.questions,
      isFound: !form.isLost,
    );

    if (errors.isNotEmpty || form.rejectedPhotoIndices.isNotEmpty || qError != null) {
      emit(form.copyWith(
        title: trimmedTitle,
        errors: errors,
        questionsError: qError,
        hasInvalidFile: form.rejectedPhotoIndices.isNotEmpty,
      ));
      return;
    }

    emit(form.copyWith(
      title: trimmedTitle,
      errors: const {},
      clearQuestionsError: true,
      isSubmitting: true,
      clearSubmitFailure: true,
    ));

    try {
      final cityId = form.cityId ?? await getSelectedCityId();

      final trimmedDescription = form.description?.trim();
      final trimmedPrivateDetails = form.privateDetails?.trim();

      final refCode = await createReport(CreateReportParams(
        type: form.isLost ? 'lost' : 'found',
        title: trimmedTitle,
        categoryId: form.categoryId!,
        cityId: cityId,
        areaId: form.areaId!,
        images: validPhotos,
        itemDate: form.date,
        description: trimmedDescription != null && trimmedDescription.isNotEmpty
            ? trimmedDescription
            : null,
        privateDetails:
            trimmedPrivateDetails != null && trimmedPrivateDetails.isNotEmpty
                ? trimmedPrivateDetails
                : null,
        questions: form.isLost
            ? null
            : form.questions.map((q) => q.toJson()).toList(),
      ));

      emit(CreateReportSuccess(refCode));
    } on ReportFailure catch (failure) {
      emit(_currentForm.copyWith(
        isSubmitting: false,
        submitFailure: failure.type,
      ));
    } catch (_) {
      emit(_currentForm.copyWith(
        isSubmitting: false,
        submitFailure: ReportFailureType.unknown,
      ));
    }
  }
}
