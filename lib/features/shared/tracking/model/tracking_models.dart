class TrackingLocation {
  final int orderId;
  final int technicianId;
  final double latitude;
  final double longitude;
  final double accuracy;
  final double? speed;
  final double? heading;
  final int sequence;
  final DateTime recordedAt;
  final DateTime receivedAt;

  const TrackingLocation({
    required this.orderId,
    required this.technicianId,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.speed,
    required this.heading,
    required this.sequence,
    required this.recordedAt,
    required this.receivedAt,
  });

  factory TrackingLocation.fromJson(Map<String, dynamic> json) {
    final latitude = (json['latitude'] as num?)?.toDouble();
    final longitude = (json['longitude'] as num?)?.toDouble();
    final recordedAt = DateTime.tryParse(
      json['recorded_at']?.toString() ?? '',
    );
    final receivedAt = DateTime.tryParse(
      json['received_at']?.toString() ?? '',
    );
    if (latitude == null ||
        longitude == null ||
        recordedAt == null ||
        receivedAt == null) {
      throw const FormatException('Invalid tracking location response');
    }

    return TrackingLocation(
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      technicianId: (json['technician_id'] as num?)?.toInt() ?? 0,
      latitude: latitude,
      longitude: longitude,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
      speed: (json['speed'] as num?)?.toDouble(),
      heading: (json['heading'] as num?)?.toDouble(),
      sequence: (json['sequence'] as num?)?.toInt() ?? 0,
      recordedAt: recordedAt,
      receivedAt: receivedAt,
    );
  }

  bool get hasValidCoordinates =>
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;
}

class CurrentTracking {
  final int orderId;
  final String status;
  final bool stale;
  final TrackingLocation? location;
  final DateTime? serverTime;
  final String? endReason;

  const CurrentTracking({
    required this.orderId,
    required this.status,
    required this.stale,
    required this.location,
    required this.serverTime,
    this.endReason,
  });

  factory CurrentTracking.fromJson(Map<String, dynamic> json) {
    final locationJson = json['last_location'];
    final serverTime = DateTime.tryParse(
      json['server_time']?.toString() ?? '',
    );
    return CurrentTracking(
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      status: json['tracking_status']?.toString() ?? 'NOT_STARTED',
      stale: json['stale'] == true,
      location: locationJson is Map<String, dynamic>
          ? TrackingLocation.fromJson(locationJson)
          : null,
      serverTime: serverTime,
    );
  }

  CurrentTracking copyWith({
    String? status,
    bool? stale,
    TrackingLocation? location,
    bool clearLocation = false,
    String? endReason,
  }) {
    return CurrentTracking(
      orderId: orderId,
      status: status ?? this.status,
      stale: stale ?? this.stale,
      location: clearLocation ? null : location ?? this.location,
      serverTime: serverTime,
      endReason: endReason ?? this.endReason,
    );
  }

  bool shouldApply(TrackingLocation incoming) {
    return incoming.orderId == orderId &&
        incoming.hasValidCoordinates &&
        (location == null || incoming.sequence > location!.sequence);
  }

  bool get isStale {
    if (stale) return true;
    final currentLocation = location;
    return currentLocation != null &&
        DateTime.now().difference(currentLocation.receivedAt).inSeconds > 60;
  }
}

enum TrackingConnectionStatus {
  idle,
  connecting,
  connected,
  reconnecting,
  ended,
  error,
}

class TrackingEvent {
  final String type;
  final int orderId;
  final TrackingLocation? location;
  final String? reason;

  const TrackingEvent({
    required this.type,
    required this.orderId,
    this.location,
    this.reason,
  });

  factory TrackingEvent.fromJson(Map<String, dynamic> json) {
    final locationJson = json['location'];
    return TrackingEvent(
      type: json['event_type']?.toString() ?? '',
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      location: locationJson is Map<String, dynamic>
          ? TrackingLocation.fromJson(locationJson)
          : null,
      reason: json['reason']?.toString(),
    );
  }
}
