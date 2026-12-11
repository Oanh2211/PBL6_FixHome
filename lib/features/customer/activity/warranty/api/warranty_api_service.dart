import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fixhome/common/network/dio_client.dart';
import 'package:fixhome/features/customer/activity/warranty/model/warranty_request_model.dart';
import 'package:fixhome/features/customer/home/booking/api/booking_media_api.dart';
import 'package:fixhome/features/customer/home/booking/models/media_model.dart';

class WarrantyApiService {
  final Dio _dio;
  final BookingMediaApi _mediaApi;

  WarrantyApiService({Dio? dio, BookingMediaApi? mediaApi})
      : _dio = dio ?? DioClient.instance,
        _mediaApi = mediaApi ?? BookingMediaApi(dio: dio ?? DioClient.instance);

  /// GET /warranty-requests
  Future<WarrantyPageResponse> getWarrantyRequests({
    int page = 0,
    int size = 50,
  }) async {
    final response = await _dio.get(
      '/warranty-requests',
      queryParameters: {
        'page': page,
        'size': size,
        'sort': 'createdAt,desc',
      },
    );

    final data = response.data;
    if (data is Map<String, dynamic>) {
      return WarrantyPageResponse.fromJson(data);
    }

    if (data is List) {
      final items = data
          .whereType<Map<String, dynamic>>()
          .map(WarrantyRequestModel.fromJson)
          .toList();
      return WarrantyPageResponse(
        content: items,
        page: page,
        pageSize: size,
        totalElements: items.length,
        totalPages: 1,
        first: true,
        last: true,
      );
    }

    return const WarrantyPageResponse(
      content: [],
      page: 0,
      pageSize: 50,
      totalElements: 0,
      totalPages: 1,
      first: true,
      last: true,
    );
  }

  /// GET /warranty-requests/{id}
  Future<WarrantyRequestModel> getWarrantyDetail(int id) async {
    final response = await _dio.get('/warranty-requests/$id');
    return WarrantyRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  /// POST /repair-orders/{orderId}/warranty-requests
  Future<WarrantyRequestModel> createWarrantyRequest({
    required int orderId,
    required String issueDescription,
    List<int> mediaIds = const [],
  }) async {
    final response = await _dio.post(
      '/repair-orders/$orderId/warranty-requests',
      data: {
        'issue_description': issueDescription,
        'media_ids': mediaIds,
      },
    );
    return WarrantyRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  /// POST /warranty-requests/{id}/confirm-schedule
  Future<WarrantyRequestModel> confirmSchedule({
    required int warrantyId,
    required int scheduleVersion,
  }) async {
    final response = await _dio.post(
      '/warranty-requests/$warrantyId/confirm-schedule',
      data: {'schedule_version': scheduleVersion},
    );
    return WarrantyRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  /// Upload media via /media/upload-intents -> Cloudinary -> /media/upload-intents/{id}/complete
  Future<MediaModel> uploadMedia({
    required File file,
    required String mediaType,
  }) {
    return _mediaApi.uploadMedia(file: file, mediaType: mediaType);
  }
}
