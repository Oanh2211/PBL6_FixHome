import 'dart:async';

import 'package:fixhome/features/shared/tracking/api/tracking_api_service.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationTrackingException implements Exception {
  final String code;

  const LocationTrackingException(this.code);
}

class TechnicianLocationTrackingService {
  TechnicianLocationTrackingService._();

  static final TechnicianLocationTrackingService instance =
      TechnicianLocationTrackingService._();

  final TrackingApiService _api = TrackingApiService();
  StreamSubscription<Position>? _positionSubscription;
  Timer? _heartbeatTimer;
  Future<void>? _flushFuture;
  Position? _pendingPosition;
  int? _activeOrderId;
  bool _stopped = true;
  bool _lastUploadFailed = false;
  bool _heartbeatInProgress = false;
  void Function()? _onUploadError;

  bool get isTracking => !_stopped;

  void detachErrorListener() {
    _onUploadError = null;
  }

  Future<void> start(
    int orderId, {
    required void Function() onUploadError,
  }) async {
    if (isTracking && _activeOrderId == orderId) {
      _onUploadError = onUploadError;
      return;
    }
    await stop();

    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationTrackingException('location_disabled');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const LocationTrackingException('permission_denied');
    }

    _activeOrderId = orderId;
    _stopped = false;
    _lastUploadFailed = false;
    _onUploadError = onUploadError;

    final settings = _locationSettings;
    try {
      final initialPosition = await Geolocator.getCurrentPosition(
        locationSettings: settings,
      );
      if (_stopped || _activeOrderId != orderId) return;
      _enqueuePosition(initialPosition);
    } catch (error) {
      _stopped = true;
      _activeOrderId = null;
      throw LocationTrackingException(
        error is TimeoutException ? 'location_timeout' : 'location_unavailable',
      );
    }

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: settings,
    ).listen(_enqueuePosition, onError: (_) => _notifyUploadError());
    _heartbeatTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => unawaited(_sendHeartbeat()),
    );
  }

  Future<bool> stopAndFlush() async {
    final wasTracking = _activeOrderId != null;
    _stopped = true;
    _onUploadError = null;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    await _positionSubscription?.cancel();
    _positionSubscription = null;

    await _flush();
    _activeOrderId = null;
    _onUploadError = null;
    return wasTracking && !_lastUploadFailed;
  }

  Future<void> stop() async {
    _stopped = true;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    _pendingPosition = null;
    await _flush();
    _activeOrderId = null;
    _onUploadError = null;
  }

  void _enqueuePosition(Position position) {
    if (_stopped || !_isUsable(position)) return;
    _pendingPosition = position;
    unawaited(_flush());
  }

  Future<void> _sendHeartbeat() async {
    if (_stopped || _heartbeatInProgress) return;
    _heartbeatInProgress = true;
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: _locationSettings,
      );
      if (_isUsable(position)) _enqueuePosition(position);
    } catch (_) {
      _notifyUploadError();
    } finally {
      _heartbeatInProgress = false;
    }
  }

  bool _isUsable(Position position) {
    final age = DateTime.now().difference(position.timestamp);
    return position.latitude >= -90 &&
        position.latitude <= 90 &&
        position.longitude >= -180 &&
        position.longitude <= 180 &&
        position.accuracy > 0 &&
        position.accuracy <= 100 &&
        age.inSeconds >= -30 &&
        age.inSeconds <= 120;
  }

  Future<void> _flush() async {
    while (true) {
      final activeFlush = _flushFuture;
      if (activeFlush != null) {
        await activeFlush;
        if (identical(_flushFuture, activeFlush)) _flushFuture = null;
        continue;
      }
      if (_pendingPosition == null) return;

      final operation = _drainPendingPositions();
      _flushFuture = operation;
      try {
        await operation;
      } finally {
        if (identical(_flushFuture, operation)) _flushFuture = null;
      }
    }
  }

  Future<void> _drainPendingPositions() async {
    while (_pendingPosition != null) {
      final orderId = _activeOrderId;
      final position = _pendingPosition!;
      _pendingPosition = null;
      if (orderId == null || !_isUsable(position)) continue;

      int sequence;
      try {
        final preferences = await SharedPreferences.getInstance();
        final sequenceKey = 'tracking_sequence_$orderId';
        sequence = (preferences.getInt(sequenceKey) ?? 0) + 1;
        await preferences.setInt(sequenceKey, sequence);
      } catch (_) {
        _notifyUploadError();
        continue;
      }

      try {
        await _api.updateLocation(orderId, position, sequence);
        _lastUploadFailed = false;
      } catch (_) {
        _notifyUploadError();
      }
    }
  }

  void _notifyUploadError() {
    final shouldNotify = !_lastUploadFailed;
    _lastUploadFailed = true;
    if (shouldNotify) _onUploadError?.call();
  }

  LocationSettings get _locationSettings {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
        intervalDuration: const Duration(seconds: 5),
        timeLimit: const Duration(seconds: 15),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'FixHome',
          notificationText: 'Sharing live location while travelling.',
          notificationChannelName: 'Technician location tracking',
          enableWakeLock: true,
          setOngoing: true,
        ),
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
        activityType: ActivityType.automotiveNavigation,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
        timeLimit: const Duration(seconds: 15),
      );
    }
    return const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
      timeLimit: Duration(seconds: 15),
    );
  }
}
