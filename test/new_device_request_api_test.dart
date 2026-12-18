import 'package:dio/dio.dart';
import 'package:fixhome/features/customer/home/booking/cubit/booking_state.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/api/new_device_request_api.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/cubit/new_device_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Dio dio;
  late List<RequestOptions> sentRequests;

  Map<String, dynamic> responseItem() => {
    'id': 41,
    'category_id': 7,
    'device_name': 'Water filter',
    'issue_description': 'It is leaking',
    'media_ids': [2, 3],
    'requested_time_type': 'NOW',
    'scheduled_at': '2026-12-16T18:04:31.380Z',
    'ward_code': '20200',
    'address': 'Hanoi',
    'latitude': 21.02,
    'longitude': 105.83,
    'contact_name': 'Customer',
    'contact_phone': '0912345678',
    'customer_note': '',
    'status': 'PENDING',
    'approved_device_type_id': null,
    'order_id': null,
    'rejection_reason': null,
    'reviewed_by_account_id': null,
    'reviewed_at': null,
    'created_at': '2026-12-16T18:04:31.380Z',
  };

  setUp(() {
    sentRequests = [];
    dio = Dio(BaseOptions(baseUrl: 'https://fixhome.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          sentRequests.add(options);
          final responseData =
              options.method == 'GET' && options.path.endsWith('/41')
              ? responseItem()
              : options.method == 'GET'
              ? {
                  'content': [responseItem()],
                  'page': 0,
                  'size': 20,
                }
              : responseItem();
          handler.resolve(
            Response(requestOptions: options, data: responseData),
          );
        },
      ),
    );
  });

  test('posts a new device request to the documented endpoint', () async {
    final payload = {
      'category_id': 7,
      'device_name': 'Water filter',
      'issue_description': 'It is leaking',
      'media_ids': [2, 3],
      'requested_time_type': 'NOW',
      'scheduled_at': '2026-12-16T18:04:31.380Z',
      'ward_code': '20200',
      'address': 'Hanoi',
      'latitude': 21.02,
      'longitude': 105.83,
      'contact_name': 'Customer',
      'contact_phone': '0912345678',
      'customer_note': '',
    };

    final created = await NewDeviceRequestApi(dio: dio).createRequest(payload);

    expect(sentRequests.single.method, 'POST');
    expect(sentRequests.single.path, '/repair-orders/new-device-requests');
    expect(sentRequests.single.data, payload);
    expect(created.id, 41);
    expect(created.status, 'PENDING');
  });

  test('maps booking details to the new-device request payload', () async {
    final cubit = NewDeviceRequestCubit(NewDeviceRequestApi(dio: dio));
    final booking = BookingState(
      issueDescription: 'It is leaking',
      address: 'Hanoi',
      latitude: 21.02,
      longitude: 105.83,
      requestedTimeType: 'NOW',
      contactName: 'Customer',
      contactPhone: '0912345678',
    );

    await cubit.submit(
      categoryId: 7,
      deviceName: '  Water filter  ',
      booking: booking,
    );

    final payload = sentRequests.single.data as Map<String, dynamic>;
    expect(payload['category_id'], 7);
    expect(payload['device_name'], 'Water filter');
    expect(payload['issue_description'], 'It is leaking');
    expect(payload['requested_time_type'], 'NOW');
    expect(payload['scheduled_at'], isNull);
    expect(payload['ward_code'], '20200');
    expect(payload['address'], 'Hanoi');
    expect(payload['contact_name'], 'Customer');
    expect(cubit.state.status, NewDeviceRequestStatus.success);
    await cubit.close();
  });

  test('sends the selected UTC time for a scheduled request', () async {
    final cubit = NewDeviceRequestCubit(NewDeviceRequestApi(dio: dio));
    final scheduledAt = DateTime.utc(2026, 12, 20, 10);
    final booking = BookingState(
      requestedTimeType: 'SCHEDULED',
      scheduledAt: scheduledAt,
      issueDescription: 'It is leaking',
      address: 'Hanoi',
      latitude: 21.02,
      longitude: 105.83,
      contactName: 'Customer',
      contactPhone: '0912345678',
    );

    await cubit.submit(
      categoryId: 7,
      deviceName: 'Water filter',
      booking: booking,
    );

    final payload = sentRequests.single.data as Map<String, dynamic>;
    expect(payload['requested_time_type'], 'SCHEDULED');
    expect(payload['scheduled_at'], scheduledAt.toIso8601String());
    await cubit.close();
  });

  test(
    'loads paginated requests and refreshes an individual request',
    () async {
      final api = NewDeviceRequestApi(dio: dio);

      final requests = await api.getRequests(page: 2, size: 15);
      final detail = await api.getRequest(41);

      expect(sentRequests[0].path, '/repair-orders/new-device-requests');
      expect(sentRequests[0].queryParameters, {'page': 2, 'size': 15});
      expect(requests, hasLength(1));
      expect(requests.single.deviceName, 'Water filter');
      expect(sentRequests[1].path, '/repair-orders/new-device-requests/41');
      expect(detail.orderId, isNull);
      expect(detail.mediaIds, [2, 3]);
    },
  );
}
