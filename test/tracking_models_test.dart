import 'package:fixhome/features/shared/tracking/model/tracking_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrentTracking.fromJson', () {
    test('parses a current-location snapshot, including stale locations', () {
      final tracking = CurrentTracking.fromJson({
        'order_id': 49,
        'tracking_status': 'ACTIVE',
        'stale': true,
        'last_location': {
          'order_id': 49,
          'technician_id': 6,
          'latitude': 16.0544,
          'longitude': 108.2022,
          'accuracy': 15,
          'speed': 0,
          'heading': 0,
          'sequence': 50,
          'recorded_at': '2026-12-19T04:29:19Z',
          'received_at': '2026-12-19T04:30:21.639783053Z',
        },
        'server_time': '2026-12-19T04:34:44.640668028Z',
      });

      expect(tracking.orderId, 49);
      expect(tracking.status, 'ACTIVE');
      expect(tracking.stale, isTrue);
      expect(tracking.location?.latitude, 16.0544);
      expect(tracking.location?.longitude, 108.2022);
      expect(tracking.location?.sequence, 50);
    });
  });

  group('CurrentTracking.shouldApply', () {
    final initialLocation = TrackingLocation(
      orderId: 105,
      technicianId: 42,
      latitude: 16.0738,
      longitude: 108.2241,
      accuracy: 12.5,
      speed: 7.1,
      heading: 180,
      sequence: 125,
      recordedAt: DateTime.utc(2026, 11, 15, 7, 20, 30),
      receivedAt: DateTime.utc(2026, 11, 15, 7, 20, 31),
    );
    final tracking = CurrentTracking(
      orderId: 105,
      status: 'ACTIVE',
      stale: false,
      location: initialLocation,
      serverTime: DateTime.utc(2026, 11, 15, 7, 20, 35),
    );

    test('rejects duplicate or older sequence numbers', () {
      expect(tracking.shouldApply(initialLocation), isFalse);
      expect(
        tracking.shouldApply(
          TrackingLocation(
            orderId: 105,
            technicianId: 42,
            latitude: 16.05,
            longitude: 108.20,
            accuracy: 10,
            speed: 5,
            heading: 90,
            sequence: 124,
            recordedAt: initialLocation.recordedAt,
            receivedAt: initialLocation.receivedAt,
          ),
        ),
        isFalse,
      );
    });

    test('accepts a newer location for the same order', () {
      expect(
        tracking.shouldApply(
          TrackingLocation(
            orderId: 105,
            technicianId: 42,
            latitude: 16.08,
            longitude: 108.23,
            accuracy: 8,
            speed: 6,
            heading: 90,
            sequence: 126,
            recordedAt: initialLocation.recordedAt,
            receivedAt: initialLocation.receivedAt,
          ),
        ),
        isTrue,
      );
    });

    test('rejects locations for a different order', () {
      expect(
        tracking.shouldApply(
          TrackingLocation(
            orderId: 106,
            technicianId: 42,
            latitude: 16.08,
            longitude: 108.23,
            accuracy: 8,
            speed: 6,
            heading: 90,
            sequence: 126,
            recordedAt: initialLocation.recordedAt,
            receivedAt: initialLocation.receivedAt,
          ),
        ),
        isFalse,
      );
    });
  });
}
