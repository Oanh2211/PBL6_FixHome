import 'package:dio/dio.dart';
import 'package:fixhome/features/customer/home/booking/api/booking_media_api.dart';
import 'package:fixhome/features/customer/home/booking/models/media_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the completed media_id to load its server metadata', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://fixhome.test'));
    final sentRequests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          sentRequests.add(options);
          final responseData = options.method == 'POST'
              ? {
                  'media_id': 73,
                  'media_type': 'IMAGE',
                  'file_url': 'https://cdn.fixhome.test/image.jpg',
                  'mime_type': 'image/jpeg',
                  'file_size_bytes': 1200,
                  'duration_seconds': 0,
                }
              : {
                  'media_id': 73,
                  'media_type': 'IMAGE',
                  'file_url': 'https://cdn.fixhome.test/image.jpg',
                  'mime_type': 'image/jpeg',
                  'file_size_bytes': 1200,
                  'duration_seconds': 0,
                };
          handler.resolve(
            Response(requestOptions: options, data: responseData),
          );
        },
      ),
    );

    final media = await BookingMediaApi(dio: dio).completeUpload('intent-123');

    expect(sentRequests.map((request) => request.path), [
      '/media/upload-intents/intent-123/complete',
      '/media/73',
    ]);
    expect(media.id, 73);
    expect(media.fileUrl, 'https://cdn.fixhome.test/image.jpg');
  });

  test('rejects a media response without a usable server ID', () {
    expect(() => MediaModel.fromJson({'media_id': 0}), throwsFormatException);
  });
}
