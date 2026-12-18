import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fixhome/common/network/dio_client.dart';
import 'package:fixhome/features/technician/activity/api/technician_activity_api.dart';
import 'package:fixhome/features/technician/activity/model/technician_order_model.dart';
import 'package:fixhome/features/technician/home/register_profile/api/media_upload_api.dart';

import '../model/technician_support_ticket_model.dart';

class TechnicianSupportApi {
  static const String defaultRequestType = 'SUPPORT';
  static const String defaultCategory = 'CUSTOMER_ISSUE';

  final Dio _dio;
  final TechnicianActivityApi _activityApi;
  final MediaUploadApi _mediaApi;

  TechnicianSupportApi({Dio? dio})
    : _dio = dio ?? DioClient.instance,
      _activityApi = TechnicianActivityApi(),
      _mediaApi = MediaUploadApi(dio: dio ?? DioClient.instance);

  Future<List<TechnicianSupportTicketModel>> getTickets({
    int page = 0,
    int pageSize = 20,
    String? status,
  }) async {
    final response = await _dio.get(
      '/technician/support-tickets',
      queryParameters: {
        'page': page,
        'page_size': pageSize,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final payload = _responseData(response.data);
    final content = payload is Map ? payload['content'] : payload;
    if (content is! List) {
      throw const FormatException('Invalid support ticket list response');
    }
    return content.map((item) {
      if (item is! Map) {
        throw const FormatException('Invalid support ticket list item');
      }
      return TechnicianSupportTicketModel.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  Future<TechnicianSupportTicketModel> getTicketDetail(int ticketId) async {
    final response = await _dio.get('/technician/support-tickets/$ticketId');
    return TechnicianSupportTicketModel.fromJson(_responseMap(response.data));
  }

  Future<TechnicianSupportTicketModel> createTicket({
    required String subject,
    required String content,
    String requestType = defaultRequestType,
    String category = defaultCategory,
    int? orderId,
    List<int> mediaIds = const [],
  }) async {
    final response = await _dio.post(
      '/technician/support-tickets',
      data: {
        'request_type': requestType,
        'category': category,
        'subject': subject,
        'content': content,
        'order_id': ?orderId,
        'media_ids': mediaIds,
      },
    );
    return TechnicianSupportTicketModel.fromJson(_responseMap(response.data));
  }

  Future<List<TechnicianOrderModel>> getAssignedOrders() {
    return _activityApi.getAssignedOrders(
      scope: 'ACTIVE',
      page: 1,
      pageSize: 50,
    );
  }

  Future<int> uploadMedia(File file) async {
    final uploaded = await _mediaApi.uploadFile(file: file, mediaType: 'IMAGE');
    return uploaded.mediaId;
  }

  dynamic _responseData(dynamic data) {
    if (data is Map && data['data'] != null) return data['data'];
    return data;
  }

  Map<String, dynamic> _responseMap(dynamic data) {
    final payload = _responseData(data);
    if (payload is! Map) {
      throw const FormatException('Invalid support ticket response');
    }
    return Map<String, dynamic>.from(payload);
  }
}
