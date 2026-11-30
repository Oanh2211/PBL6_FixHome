import 'package:dio/dio.dart';
import 'package:fixhome/common/network/dio_client.dart';
import 'package:fixhome/features/shared/tracking/model/tracking_models.dart';
import 'package:geolocator/geolocator.dart';

class TrackingApiService {
  final Dio _dio;

  TrackingApiService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<CurrentTracking> getCurrent(int orderId) async {
    final response = await _dio.get(
      '/tracking/orders/$orderId/current',
      options: Options(receiveTimeout: const Duration(seconds: 15)),
    );
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid current tracking response');
    }
    return CurrentTracking.fromJson(data);
  }

  Future<void> updateLocation(int orderId, Position position, int sequence) {
    return _dio.put(
      '/tracking/orders/$orderId/location',
      data: {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        if (position.speed.isFinite && position.speed >= 0)
          'speed': position.speed,
        if (position.heading.isFinite &&
            position.heading >= 0 &&
            position.heading < 360)
          'heading': position.heading,
        'sequence': sequence,
        'recorded_at': position.timestamp.toUtc().toIso8601String(),
      },
      options: Options(
        sendTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
  }
}
