import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_json.dart';
import 'admin_api_helper.dart';

class AdminFeesService {
  final AdminApiHelper _api;

  AdminFeesService({
    Dio? dio,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 400),
      Duration(milliseconds: 900),
    ],
    AdminApiSleep? sleep,
  }) : _api = AdminApiHelper(dio: dio, retryDelays: retryDelays, sleep: sleep);

  Future<AdminMonthlyFeePage> getMonthlyFees({
    String? classId,
    String? month,
    int? year,
    String? status,
    String? search,
    int page = 1,
  }) async {
    final query = <String, dynamic>{'page': page};
    final trimmedClass = classId?.trim() ?? '';
    if (trimmedClass.isNotEmpty) query['class_id'] = trimmedClass;
    final trimmedMonth = month?.trim() ?? '';
    if (trimmedMonth.isNotEmpty) query['month'] = trimmedMonth;
    if (year != null) query['year'] = year;
    final trimmedStatus = status?.trim() ?? '';
    if (trimmedStatus.isNotEmpty) query['status'] = trimmedStatus;
    final trimmedSearch = search?.trim() ?? '';
    if (trimmedSearch.isNotEmpty) query['search'] = trimmedSearch;

    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFees,
      queryParameters: query,
    );
    return AdminMonthlyFeePage.fromPayload(payload, page: page);
  }

  Future<AdminMonthlyFee> getMonthlyFee(String id) async {
    final payload = await _api.get(ApiEndpoints.adminMonthlyFee(id));
    return AdminMonthlyFee.fromJson(_expectMap(payload));
  }

  Future<AdminMonthlyFeeOptions> getMonthlyFeeCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminMonthlyFeeCreateOptions);
    return AdminMonthlyFeeOptions.fromJson(payload);
  }

  Future<AdminMonthlyFeeOptions> getMonthlyFeeEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminMonthlyFeeEditOptions(id));
    return AdminMonthlyFeeOptions.fromJson(payload);
  }

  Future<AdminMutationResult> createMonthlyFee({
    required Map<String, dynamic> fields,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminMonthlyFees,
      data: fields,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateMonthlyFee(
    String id, {
    required Map<String, dynamic> fields,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminMonthlyFee(id),
      data: fields,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<num?> getClassMonthlyFeeAmount(String classId) async {
    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFeeAmountLookup,
      queryParameters: {'class_id': classId},
    );
    if (payload is Map) {
      final root = AdminJson.map(payload);
      final nested = AdminJson.firstMap(root, const [
        'amount',
        'monthly_fee_amount',
        'fee_amount',
        'data',
      ]);
      return AdminJson.number(
            AdminJson.firstValue(root, const [
              'amount',
              'monthly_fee_amount',
              'fee_amount',
              'monthly_amount',
            ]),
          ) ??
          AdminJson.number(
            AdminJson.firstValue(nested, const [
              'amount',
              'monthly_fee_amount',
              'fee_amount',
            ]),
          );
    }
    return AdminJson.number(payload);
  }

  Future<List<AdminOption>> getStudentsByClass(String classId) async {
    final payload = await _api.get(
      ApiEndpoints.adminStudentsByClass,
      queryParameters: {'class_id': classId},
    );
    return _extractOptions(payload, const [
      'students',
      'student_list',
      'items',
      'records',
      'results',
      'data',
    ]);
  }

  Future<AdminMonthlyFeePage> getUnpaidFees() async {
    final items = <AdminMonthlyFee>[];
    final ids = <String>{};
    var page = 1;
    var hasMore = true;
    AdminMonthlyFeePage? first;
    while (hasMore && page <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminUnpaidMonthlyFees,
        queryParameters: {'page': page},
      );
      final result = AdminMonthlyFeePage.fromPayload(payload, page: page);
      first ??= result;
      for (final item in result.items) {
        final key = item.id.isNotEmpty
            ? item.id
            : '${item.studentId}|${item.month}|${item.paymentYear}';
        if (ids.add(key)) items.add(item);
      }
      hasMore = result.hasMore && result.items.isNotEmpty;
      page++;
    }
    return AdminMonthlyFeePage(
      items: items,
      page: 1,
      total: first?.total ?? items.length,
      lastPage: 1,
      hasMore: false,
    );
  }

  Future<AdminFeeReport> getClassFeeReport({
    required String classId,
    int? year,
  }) async {
    final query = <String, dynamic>{'class_id': classId};
    if (year != null) query['year'] = year;
    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFeesClassReport,
      queryParameters: query,
    );
    return AdminFeeReport.fromJson(payload);
  }

  Future<AdminFeeReport> getStudentFeeReport({
    required String studentId,
    int? year,
  }) async {
    final query = <String, dynamic>{'student_id': studentId};
    if (year != null) query['year'] = year;
    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFeesStudentReport,
      queryParameters: query,
    );
    return AdminFeeReport.fromJson(payload);
  }

  Future<AdminFeeCollectionOptions> getFeeCollectionCreateOptions() async {
    final payload = await _api.get(
      ApiEndpoints.adminFeeCollectionCreateOptions,
    );
    return AdminFeeCollectionOptions.fromJson(payload);
  }

  Future<List<AdminOption>> getFeeCollectionStudents(String classId) async {
    final payload = await _api.get(
      ApiEndpoints.adminFeeCollectionStudents,
      queryParameters: {'class_id': classId},
    );
    return _extractOptions(payload, const [
      'students',
      'student_list',
      'items',
      'records',
      'results',
      'data',
    ]);
  }

  Future<AdminMutationResult> createFeeCollection({
    required String classId,
    required String studentId,
    required String date,
    required List<AdminFeeLine> fees,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminFeeCollections,
      data: {
        'class_id': _idValue(classId),
        'student_id': _idValue(studentId),
        'date': date,
        'fees': fees
            .map(
              (line) => {
                'fee_type_id': _idValue(line.feeTypeId),
                'amount': line.amount,
              },
            )
            .toList(growable: false),
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminFinancePage> getFinances({int page = 1}) async {
    final payload = await _api.get(
      ApiEndpoints.adminFinances,
      queryParameters: {'page': page},
    );
    return AdminFinancePage.fromPayload(payload, page: page);
  }

  Future<AdminOtherFeeReceipt> getFinance(String id) async {
    final payload = await _api.get(ApiEndpoints.adminFinance(id));
    return AdminOtherFeeReceipt.fromJson(_expectMap(payload));
  }

  Future<AdminFeeCollectionOptions> getFinanceEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminFinanceEditOptions(id));
    return AdminFeeCollectionOptions.fromJson(payload);
  }

  Future<AdminMutationResult> updateFinance(
    String id, {
    required String studentId,
    required String date,
    required List<AdminFeeLine> fees,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminFinance(id),
      data: {
        'student_id': _idValue(studentId),
        'date': date,
        'fees': fees
            .map(
              (line) => {
                'fee_type_id': _idValue(line.feeTypeId),
                'amount': line.amount,
              },
            )
            .toList(growable: false),
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminFeeType>> getFeeTypes() async {
    final payload = await _api.get(ApiEndpoints.adminFeeTypes);
    return AdminFeeType.listFromPayload(payload);
  }

  Future<AdminFeeTypeFormOptions> getFeeTypeCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminFeeTypeCreateOptions);
    return AdminFeeTypeFormOptions.fromJson(payload);
  }

  Future<AdminFeeTypeFormOptions> getFeeTypeEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminFeeTypeEditOptions(id));
    return AdminFeeTypeFormOptions.fromJson(payload);
  }

  Future<AdminMutationResult> createFeeType({
    required String name,
    String? description,
    bool isActive = true,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminFeeTypes,
      data: {
        'name': name,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        'is_active': isActive,
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateFeeType(
    String id, {
    required String name,
    String? description,
    bool isActive = true,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminFeeType(id),
      data: {
        'name': name,
        'description': description?.trim() ?? '',
        'is_active': isActive,
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminMonthlyFeeAmount>> getMonthlyFeeAmounts() async {
    final payload = await _api.get(ApiEndpoints.adminMonthlyFeeAmounts);
    return AdminMonthlyFeeAmount.listFromPayload(payload);
  }

  Future<AdminMonthlyFeeAmountOptions>
  getMonthlyFeeAmountCreateOptions() async {
    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFeeAmountCreateOptions,
    );
    return AdminMonthlyFeeAmountOptions.fromJson(payload);
  }

  Future<AdminMonthlyFeeAmountOptions> getMonthlyFeeAmountEditOptions(
    String id,
  ) async {
    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFeeAmountEditOptions(id),
    );
    return AdminMonthlyFeeAmountOptions.fromJson(payload);
  }

  Future<AdminMutationResult> createMonthlyFeeAmount({
    required String classId,
    required num amount,
    String status = 'active',
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminMonthlyFeeAmounts,
      data: {'class_id': classId, 'amount': amount, 'status': status},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateMonthlyFeeAmount(
    String id, {
    required String classId,
    required num amount,
    String status = 'active',
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminMonthlyFeeAmount(id),
      data: {'class_id': classId, 'amount': amount, 'status': status},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminOption>> getNotificationClasses() async {
    final payload = await _api.get(ApiEndpoints.adminNotificationOptions);
    return _extractOptions(payload, const [
      'classes',
      'class_list',
      'class_batches',
      'batches',
      'data',
    ]);
  }

  Future<AdminMutationResult> sendFeeReminder({
    required String title,
    required String message,
    required String audience,
    required String deliveryChannel,
    String? classId,
    List<String>? userIds,
  }) async {
    final data = <String, dynamic>{
      'title': title,
      'message': message,
      'type': audience,
      'delivery_channel': deliveryChannel,
    };
    if (audience == 'class' && classId != null && classId.isNotEmpty) {
      data['class_id'] = _idValue(classId);
    }
    if (audience == 'individual' && userIds != null && userIds.isNotEmpty) {
      data['user_ids'] = userIds.map(_idValue).toList(growable: false);
    }
    final payload = await _api.postJson(
      ApiEndpoints.adminNotificationsSend,
      data: data,
    );
    return AdminMutationResult.fromJson(payload);
  }

  static Map<String, dynamic> _expectMap(dynamic payload) {
    if (payload is Map) return AdminJson.map(payload);
    throw AdminApiHelper.invalidResponse();
  }

  static List<AdminOption> _extractOptions(dynamic payload, List<String> keys) {
    if (payload is List) return AdminOption.listFrom(payload);
    if (payload is Map) {
      final root = AdminJson.map(payload);
      for (final key in keys) {
        final value = root[key];
        if (value is List) return AdminOption.listFrom(value);
        if (value is Map) {
          final nested = AdminJson.map(value);
          for (final nestedKey in keys) {
            final nestedValue = nested[nestedKey];
            if (nestedValue is List) return AdminOption.listFrom(nestedValue);
          }
        }
      }
    }
    return const [];
  }

  static Object _idValue(String? id) => int.tryParse(id ?? '') ?? id ?? '';
}
