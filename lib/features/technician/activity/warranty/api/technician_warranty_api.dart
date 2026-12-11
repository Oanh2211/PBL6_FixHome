import 'package:fixhome/common/network/dio_client.dart';
import 'package:dio/dio.dart';
import '../model/warranty_request_model.dart';

class TechnicianWarrantyApi {
  final Dio _dio = DioClient.instance;
  final Map<int, String> _categoryNames = {};
  final Map<int, Map<int, String>> _deviceNames = {};
  final Set<int> _loadedDeviceCategories = {};

  Future<List<TechnicianWarrantyRequestModel>> getRequests({
    int page = 0,
    int size = 20,
    String? status,
  }) async {
    final response = await _dio.get(
      '/technician/warranty-requests',
      queryParameters: {
        'page': page,
        'size': size,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );

    final data = response.data;
    final list = data is Map<String, dynamic>
        ? (data['content'] as List<dynamic>? ??
              data['data'] as List<dynamic>? ??
              const [])
        : data as List<dynamic>;
    final requests = list
        .whereType<Map<String, dynamic>>()
        .toList();
    return _parseRequests(requests);
  }

  Future<TechnicianWarrantyRequestModel> getRequest(int id) async {
    final response = await _dio.get('/technician/warranty-requests/$id');
    final requests = await _parseRequests([
      response.data as Map<String, dynamic>,
    ]);
    return requests.single;
  }

  Future<List<TechnicianWarrantyRequestModel>> _parseRequests(
    List<Map<String, dynamic>> rows,
  ) async {
    final categoryIds = <int>{};
    final deviceCategoryIds = <int>{};

    for (final row in rows) {
      final device = row['device'] is Map<String, dynamic>
          ? row['device'] as Map<String, dynamic>
          : const <String, dynamic>{};
      final categoryId = (device['category_id'] as num?)?.toInt() ?? 0;
      final deviceTypeId = (device['device_type_id'] as num?)?.toInt() ?? 0;
      if (categoryId == 0) continue;

      if ((device['category_name']?.toString().isEmpty ?? true) &&
          !_categoryNames.containsKey(categoryId)) {
        categoryIds.add(categoryId);
      }
      if (deviceTypeId != 0 &&
          (device['device_type_name']?.toString().isEmpty ?? true) &&
          !_loadedDeviceCategories.contains(categoryId)) {
        deviceCategoryIds.add(categoryId);
      }
    }

    await Future.wait([
      ...categoryIds.map(_loadCategoryName),
      ...deviceCategoryIds.map(_loadDeviceNames),
    ]);

    return rows.map(_requestWithCatalogNames).toList();
  }

  Future<void> _loadCategoryName(int categoryId) async {
    final response = await _dio.get('/service-categories/$categoryId');
    final payload = response.data;
    final data = payload is Map<String, dynamic> && payload['data'] is Map
        ? payload['data'] as Map
        : payload;
    if (data is! Map || data['name'] == null) {
      throw const FormatException('Invalid service category response');
    }
    _categoryNames[categoryId] = data['name'].toString();
  }

  Future<void> _loadDeviceNames(int categoryId) async {
    final response = await _dio.get(
      '/service-categories/$categoryId/device-types',
    );
    final payload = response.data;
    final rows = payload is List
        ? payload
        : payload is Map<String, dynamic>
        ? payload['content'] ?? payload['data']
        : null;
    if (rows is! List) {
      throw const FormatException('Invalid device type response');
    }

    _deviceNames[categoryId] = {
      for (final item in rows)
        if (item is Map<String, dynamic> && item['id'] is num)
          (item['id'] as num).toInt(): item['name']?.toString() ?? '',
    };
    _loadedDeviceCategories.add(categoryId);
  }

  TechnicianWarrantyRequestModel _requestWithCatalogNames(
    Map<String, dynamic> row,
  ) {
    final device = row['device'] is Map<String, dynamic>
        ? row['device'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final categoryId = (device['category_id'] as num?)?.toInt() ?? 0;
    final deviceTypeId = (device['device_type_id'] as num?)?.toInt() ?? 0;
    final categoryName = device['category_name']?.toString() ?? '';
    final deviceTypeName = device['device_type_name']?.toString() ?? '';
    final enrichedDevice = <String, dynamic>{
      ...device,
      if (categoryName.isEmpty && _categoryNames[categoryId] != null)
        'category_name': _categoryNames[categoryId],
      if (deviceTypeName.isEmpty &&
          _deviceNames[categoryId]?[deviceTypeId] != null)
        'device_type_name': _deviceNames[categoryId]![deviceTypeId],
    };

    return TechnicianWarrantyRequestModel.fromJson({
      ...row,
      'device': enrichedDevice,
    });
  }

  Future<TechnicianWarrantyRequestModel> accept(int id) async {
    final response = await _dio.post(
      '/technician/warranty-requests/$id/accept',
    );
    return TechnicianWarrantyRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<TechnicianWarrantyRequestModel> acknowledge(int id) async {
    final response = await _dio.post(
      '/technician/warranty-requests/$id/acknowledge',
    );
    return TechnicianWarrantyRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<TechnicianWarrantyRequestModel> decline({
    required int id,
    required String reason,
  }) async {
    final response = await _dio.post(
      '/technician/warranty-requests/$id/decline',
      data: {'reason': reason},
    );
    return TechnicianWarrantyRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<TechnicianWarrantyRequestModel> proposeSchedule({
    required int id,
    required DateTime scheduledAt,
  }) async {
    final response = await _dio.post(
      '/technician/warranty-requests/$id/propose-schedule',
      data: {'scheduled_at': scheduledAt.toUtc().toIso8601String()},
    );
    return TechnicianWarrantyRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<TechnicianWarrantyRequestModel> complete({
    required int id,
    required bool covered,
    required String result,
    String? notCoveredReason,
  }) async {
    final response = await _dio.post(
      '/technician/warranty-requests/$id/complete',
      data: {
        'covered': covered,
        'result': result,
        if (!covered && notCoveredReason != null)
          'not_covered_reason': notCoveredReason,
      },
    );
    return TechnicianWarrantyRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
