import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fixhome/common/network/dio_client.dart';
import 'package:fixhome/features/customer/home/booking/api/booking_media_api.dart';
import '../model/complaint_model.dart';

class ComplaintApi {
  final Dio _dio;
  final BookingMediaApi _mediaApi;

  ComplaintApi({Dio? dio})
    : _dio = dio ?? DioClient.instance,
      _mediaApi = BookingMediaApi(dio: dio ?? DioClient.instance);

  Future<List<ComplaintModel>> getComplaints({
    int page = 0,
    int pageSize = 20,
    String? status,
  }) async {
    final response = await _dio.get(
      '/customer/complaints',
      queryParameters: {
        'page': page,
        'page_size': pageSize,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final data = response.data;
    final list = data is Map<String, dynamic>
        ? (data['content'] as List<dynamic>? ??
              data['data'] as List<dynamic>? ??
              const [])
        : data is List
        ? data
        : const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ComplaintModel.fromJson)
        .toList();
  }

  Future<ComplaintModel> getComplaintDetail(int complaintId) async {
    final response = await _dio.get('/customer/complaints/$complaintId');
    return ComplaintModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<ComplaintModel> createComplaint({
    required int orderId,
    required String complaintType,
    required String content,
    List<int> mediaIds = const [],
  }) async {
    final response = await _dio.post(
      '/customer/complaints',
      data: {
        'order_id': orderId,
        'complaint_type': complaintType,
        'content': content,
        'media_ids': mediaIds,
      },
    );
    return ComplaintModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<int> uploadMedia(File file, {required String mediaType}) async {
    final media = await _mediaApi.uploadMedia(file: file, mediaType: mediaType);
    return media.id;
  }
}
