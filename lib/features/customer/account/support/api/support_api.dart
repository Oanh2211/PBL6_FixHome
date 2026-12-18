import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fixhome/common/network/dio_client.dart';
import 'package:fixhome/features/customer/activity/model/repair_order_model.dart';
import 'package:fixhome/features/customer/home/booking/api/booking_media_api.dart';
import 'package:fixhome/features/customer/home/booking/models/media_model.dart';

import '../model/support_ticket_model.dart';

class SupportApi {
  static const String defaultCategory = 'WALLET_PAYMENT';

  final Dio _dio;
  final BookingMediaApi _mediaApi;

  SupportApi({Dio? dio})
    : _dio = dio ?? DioClient.instance,
      _mediaApi = BookingMediaApi(dio: dio ?? DioClient.instance);

  Future<List<SupportTicketModel>> getTickets({
    int page = 0,
    int pageSize = 20,
    String? status,
  }) async {
    final response = await _dio.get(
      '/customer/support-tickets',
      queryParameters: {
        'page': page,
        'page_size': pageSize,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    return _parseList(response.data, SupportTicketModel.fromJson);
  }

  Future<SupportTicketModel> getTicketDetail(int ticketId) async {
    final response = await _dio.get('/customer/support-tickets/$ticketId');
    return SupportTicketModel.fromJson(_parseObject(response.data));
  }

  Future<SupportTicketModel> createTicket({
    required String subject,
    required String content,
    String category = defaultCategory,
    int? orderId,
    List<int> mediaIds = const [],
  }) async {
    final response = await _dio.post(
      '/customer/support-tickets',
      data: {
        'category': category,
        'subject': subject,
        'content': content,
        'order_id': ?orderId,
        'media_ids': mediaIds,
      },
    );
    return SupportTicketModel.fromJson(_parseObject(response.data));
  }

  Future<List<RepairOrderModel>> getOrdersForSelection() async {
    final response = await _dio.get(
      '/repair-orders',
      queryParameters: {'page': 0, 'size': 50, 'sort': 'createdAt,desc'},
    );
    return _parseList(response.data, RepairOrderModel.fromJson);
  }

  Future<MediaModel> uploadMedia(File file, {required String mediaType}) {
    return _mediaApi.uploadMedia(file: file, mediaType: mediaType);
  }

  List<T> _parseList<T>(
    dynamic response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final content = response is Map ? response['content'] : response;
    if (content is! List) {
      throw const FormatException('Invalid paginated list response');
    }
    return content.map((item) {
      if (item is! Map) {
        throw const FormatException('Invalid item in paginated list response');
      }
      return fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Map<String, dynamic> _parseObject(dynamic response) {
    if (response is Map) return Map<String, dynamic>.from(response);
    throw const FormatException('Invalid support ticket response');
  }
}
