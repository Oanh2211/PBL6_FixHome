import 'package:dio/dio.dart';
import 'package:fixhome/features/customer/activity/api/activity_api_service.dart';
import 'package:fixhome/features/customer/activity/cubit/order_tracking_cubit.dart';
import 'package:fixhome/features/customer/activity/cubit/order_tracking_state.dart';
import 'package:fixhome/features/customer/activity/model/repair_order_model.dart';
import 'package:fixhome/features/shared/tracking/api/tracking_api_service.dart';
import 'package:fixhome/features/shared/tracking/api/tracking_socket_service.dart';
import 'package:fixhome/features/shared/tracking/model/tracking_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeActivityApiService extends ActivityApiService {
  @override
  Future<RepairOrderModel> getOrderDetail(int orderId) async {
    return RepairOrderModel(
      id: orderId,
      orderCode: 'ORD-$orderId',
      customerId: 1,
      technicianId: 7,
      categoryId: 1,
      deviceTypeId: 1,
      status: 'TRAVELLING',
      issueDescription: '',
      address: '',
    );
  }
}

class _FakeTrackingApiService extends TrackingApiService {
  _FakeTrackingApiService(this._snapshots) : super(dio: Dio());

  final Map<int, CurrentTracking> _snapshots;

  @override
  Future<CurrentTracking> getCurrent(int orderId) async => _snapshots[orderId]!;
}

class _FakeTrackingSocketService extends TrackingSocketService {
  final Map<int, void Function(TrackingEvent)> eventHandlers = {};

  @override
  Future<void> connect({
    required int orderId,
    required String accessToken,
    required void Function() onConnected,
    required void Function(TrackingEvent event) onEvent,
    required void Function(bool connected) onConnectionChanged,
    required void Function(Object error) onError,
  }) async {
    eventHandlers[orderId] = onEvent;
  }

  @override
  Future<void> disconnect() async {}
}

TrackingLocation _location(int orderId, int sequence) {
  return TrackingLocation(
    orderId: orderId,
    technicianId: 7,
    latitude: 16 + sequence / 10000,
    longitude: 108 + sequence / 10000,
    accuracy: 10,
    speed: 0,
    heading: 0,
    sequence: sequence,
    recordedAt: DateTime.utc(2026, 12, 19),
    receivedAt: DateTime.utc(2026, 12, 19),
  );
}

CurrentTracking _snapshot(int orderId, int sequence) {
  return CurrentTracking(
    orderId: orderId,
    status: 'ACTIVE',
    stale: false,
    location: _location(orderId, sequence),
    serverTime: DateTime.utc(2026, 12, 19),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'uses the new order location and applies its WebSocket updates',
    () async {
      SharedPreferences.setMockInitialValues({'access_token': 'test-token'});
      final socket = _FakeTrackingSocketService();
      final cubit = OrderTrackingCubit(
        _FakeActivityApiService(),
        trackingApi: _FakeTrackingApiService({
          49: _snapshot(49, 50),
          50: _snapshot(50, 14),
        }),
        trackingSocket: socket,
      );
      addTearDown(cubit.close);

      await cubit.fetchOrderDetail(49);
      await Future<void>.delayed(Duration.zero);
      expect(
        (cubit.state as OrderTrackingLoaded).tracking?.location?.sequence,
        50,
      );

      await cubit.fetchOrderDetail(50);
      await Future<void>.delayed(Duration.zero);
      var tracking = (cubit.state as OrderTrackingLoaded).tracking!;
      expect(tracking.orderId, 50);
      expect(tracking.location?.orderId, 50);
      expect(tracking.location?.sequence, 14);

      socket.eventHandlers[50]!(
        TrackingEvent(
          type: 'LOCATION_UPDATED',
          orderId: 50,
          location: _location(50, 15),
        ),
      );

      tracking = (cubit.state as OrderTrackingLoaded).tracking!;
      expect(tracking.location?.sequence, 15);
    },
  );
}
