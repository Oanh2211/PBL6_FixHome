import 'package:fixhome/features/shared/tracking/model/tracking_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
