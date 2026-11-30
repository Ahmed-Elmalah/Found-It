import 'dart:async';

import 'package:found_it/core/models/report_type.dart';
import 'package:found_it/features/explore/domain/area_entity.dart';
import 'package:found_it/features/explore/domain/category_entity.dart';
import 'package:found_it/features/explore/domain/city_entity.dart';
import 'package:found_it/features/explore/domain/explore_repository.dart';
import 'package:found_it/features/explore/domain/report_entity.dart';
import 'package:found_it/features/smart_search/data/models/smart_search_models.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_entities.dart';
import 'package:found_it/features/smart_search/domain/repositories/smart_search_repository.dart';

const cairoId = '0addd226-0300-4407-8021-9230ca310ba2';
const walletsId = '63708528-f365-439a-b7cb-1cd7be0121bf';
const maadiId = 'a6f9d378-e2ac-49ce-9b55-954c9a780a64';
const downtownId = 'd0990a0a-a634-4253-9b3f-85eef3f31d46';

Map<String, dynamic> reportRow({String id = 'r1', String title = 'محفظة جلد بني'}) => {
      'id': id,
      'ref_code': 'RPT-1040',
      'user_id': 'other-user',
      'type': 'found',
      'title': title,
      'description': 'لقيتها في محطة مترو المعادي',
      'category_id': walletsId,
      'category_name_en': 'Wallets',
      'category_name_ar': 'محافظ',
      'category_icon': 'wallet',
      'city_id': cairoId,
      'city_name_en': 'Cairo',
      'city_name_ar': 'القاهرة',
      'area_id': maadiId,
      'area_name_en': 'Maadi',
      'area_name_ar': 'المعادي',
      'item_date': '2026-11-25',
      'images': ['https://example.com/w.jpg'],
      'status': 'active',
      'created_at': '2026-11-25T18:00:00Z',
      'updated_at': '2026-11-25T18:00:00Z',
      'deleted_at': null,
    };

/// The real `analyze` answer for the metro / brown wallet description
/// (plus one result).
Map<String, dynamic> analyzeJson({String? followUp, int results = 1}) => {
      'intent': 'lost',
      'follow_up_question': followUp,
      'missing': <String>[],
      'filters': {
        'city_id': cairoId,
        'search_type': 'found',
        'category_id': walletsId,
        'area_ids': [maadiId, downtownId],
        'date_from': '2026-11-25',
        'date_to': '2026-11-25',
        'keywords': ['محفظة', 'بني', 'wallet', 'brown'],
      },
      'draft': {
        'type': 'lost',
        'title': 'محفظة بني',
        'description': 'محفظة بني ضاعت يوم الأربعاء الماضي خلال جولة بين المعادي ووسط البلد ومترو الأنفاق.',
        'private_details': 'مبلغ 200 جنيه وبطاقة شخصية باسم أحمد',
        'category_id': walletsId,
        'city_id': cairoId,
        'area_id': maadiId,
        'item_date': '2026-11-25',
      },
      'results': [for (var i = 0; i < results; i++) reportRow(id: 'r$i')],
      'remaining_today': 18,
    };

SmartSearchResult analyzeResult({String? followUp, int results = 1}) =>
    SmartSearchJson.resultFromJson(analyzeJson(followUp: followUp, results: results));

class FakeSmartSearchRepository implements SmartSearchRepository {
  SmartSearchResult Function(List<FollowUpAnswer> answers) onAnalyze =
      (_) => analyzeResult();
  List<ReportEntity> searchResults = const [];
  Object? analyzeError;
  Object? searchError;
  Completer<SmartSearchResult>? analyzeGate;

  final analyzeCalls = <({String text, String? cityId, List<FollowUpAnswer> answers})>[];
  final searchCalls = <SmartSearchFilters>[];

  @override
  Future<SmartSearchResult> analyze({
    required String text,
    String? cityId,
    List<FollowUpAnswer> answers = const [],
  }) async {
    analyzeCalls.add((text: text, cityId: cityId, answers: answers));
    final gate = analyzeGate;
    if (gate != null) return gate.future;
    if (analyzeError != null) throw analyzeError!;
    return onAnalyze(answers);
  }

  @override
  Future<List<ReportEntity>> search({
    required SmartSearchFilters filters,
    required SmartReportDraft draft,
  }) async {
    searchCalls.add(filters);
    if (searchError != null) throw searchError!;
    return searchResults;
  }
}

/// Only categories + areas are used by the smart search (chip names).
class FakeExploreRepository implements ExploreRepository {
  @override
  Future<List<CategoryEntity>> getCategories() async => const [
        CategoryEntity(id: walletsId, nameEn: 'Wallets', nameAr: 'محافظ', icon: 'wallet'),
      ];

  @override
  Future<List<AreaEntity>> getCityAreas({required String cityId, String lang = 'en'}) async =>
      const [
        AreaEntity(id: maadiId, cityId: cairoId, nameEn: 'Maadi', nameAr: 'المعادي'),
        AreaEntity(id: downtownId, cityId: cairoId, nameEn: 'Downtown', nameAr: 'وسط البلد'),
      ];

  @override
  Future<CityEntity> getCityById(String cityId) => throw UnimplementedError();

  @override
  Future<List<ReportEntity>> searchReports({
    required String cityId,
    String? query,
    ReportType? type,
    List<String>? categoryIds,
    List<String>? areaIds,
    String? dateFrom,
    String? dateTo,
    int limit = 20,
    int offset = 0,
  }) =>
      throw UnimplementedError();
}
