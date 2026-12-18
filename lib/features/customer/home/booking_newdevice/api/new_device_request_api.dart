import 'package:dio/dio.dart';
import 'package:fixhome/common/network/dio_client.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/model/new_device_request_model.dart';

class NewDeviceRequestApi {
  final Dio _dio;

  NewDeviceRequestApi({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<NewDeviceRequestModel> createRequest(
    Map<String, dynamic> request,
  ) async {
    final response = await _dio.post(
      '/repair-orders/new-device-requests',
      data: request,
    );
    final body = _responseMap(response.data);
    final data = body['data'];
    return NewDeviceRequestModel.fromJson(
      Map<String, dynamic>.from(data is Map ? data : body),
    );
  }

  Future<List<NewDeviceRequestModel>> getRequests({
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get(
      '/repair-orders/new-device-requests',
      queryParameters: {'page': page, 'size': size},
    );
    final body = _responseMap(response.data);
    final data = body['data'];
    final result = data is Map ? Map<String, dynamic>.from(data) : body;
    final content = result['content'];

    if (content is! List) {
      throw const FormatException('Invalid new-device request list response');
    }

    return content.map((item) {
      if (item is! Map) {
        throw const FormatException(
          'Invalid new-device request in list response',
        );
      }
      return NewDeviceRequestModel.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<NewDeviceRequestModel> getRequest(int requestId) async {
    final response = await _dio.get(
      '/repair-orders/new-device-requests/$requestId',
    );
    final body = _responseMap(response.data);
    final data = body['data'];
    return NewDeviceRequestModel.fromJson(
      Map<String, dynamic>.from(data is Map ? data : body),
    );
  }

  Map<String, dynamic> _responseMap(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const FormatException('Invalid new-device request response');
  }
}
