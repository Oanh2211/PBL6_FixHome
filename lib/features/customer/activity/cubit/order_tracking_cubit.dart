import 'dart:async';

import 'package:fixhome/features/customer/activity/api/activity_api_service.dart';
import 'package:fixhome/core/storage/storage.dart';
import 'package:fixhome/features/shared/tracking/api/tracking_api_service.dart';
import 'package:fixhome/features/shared/tracking/api/tracking_socket_service.dart';
import 'package:fixhome/features/shared/tracking/model/tracking_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'order_tracking_state.dart';

class OrderTrackingCubit extends Cubit<OrderTrackingState> {
  final ActivityApiService _apiService;
  final TrackingApiService _trackingApi;
  final TrackingSocketService _trackingSocket;
  CurrentTracking? _currentTracking;
  int? _activeTrackingOrderId;
  Timer? _snapshotFallback;
  Timer? _staleTimer;

  OrderTrackingCubit(
    this._apiService, {
    TrackingApiService? trackingApi,
    TrackingSocketService? trackingSocket,
  }) : _trackingApi = trackingApi ?? TrackingApiService(),
       _trackingSocket = trackingSocket ?? TrackingSocketService(),
       super(OrderTrackingInitial());

  Future<void> fetchOrderDetail(int orderId) async {
    if ((_activeTrackingOrderId != null && _activeTrackingOrderId != orderId) ||
        (_currentTracking != null && _currentTracking!.orderId != orderId)) {
      await _endTracking();
      _currentTracking = null;
    }
    emit(OrderTrackingLoading());
    try {
      final order = await _apiService.getOrderDetail(orderId);
      emit(
        OrderTrackingLoaded(
          order,
          tracking: _currentTracking,
          trackingConnection: _currentTracking?.status == 'ENDED'
              ? TrackingConnectionStatus.ended
              : TrackingConnectionStatus.idle,
        ),
      );
      if (order.technicianId != null &&
          [
            'TECHNICIAN_SELECTED',
            'TRAVELLING',
          ].contains(order.status.toUpperCase())) {
        await _connectTracking(orderId);
      } else if ([
        'ARRIVED',
        'REPAIRING',
        'PENDING_ACCEPTANCE',
        'COMPLETED',
        'CANCELLED',
      ].contains(order.status.toUpperCase())) {
        await _endTracking();
        final current = _currentTracking;
        _currentTracking = current == null || current.orderId != orderId
            ? CurrentTracking(
                orderId: orderId,
                status: 'ENDED',
                stale: false,
                location: null,
                serverTime: DateTime.now(),
              )
            : current.copyWith(status: 'ENDED');
        _updateLoadedState(
          tracking: _currentTracking,
          trackingConnection: TrackingConnectionStatus.ended,
        );
      }
    } catch (e) {
      emit(OrderTrackingError(e.toString()));
    }
  }

  Future<void> _connectTracking(int orderId) async {
    if (_activeTrackingOrderId == orderId) return;
    await _endTracking();
    _activeTrackingOrderId = orderId;
    _updateLoadedState(
      trackingConnection: TrackingConnectionStatus.connecting,
      trackingError: null,
    );
    unawaited(_loadTrackingSnapshot(orderId));

    String? token;
    try {
      token = await Storage.getAccessToken();
    } catch (_) {
      _updateLoadedState(
        trackingConnection: TrackingConnectionStatus.error,
        trackingError: 'customer.activity.tracking.auth_error',
      );
      return;
    }
    if (token == null || token.isEmpty) {
      _updateLoadedState(
        trackingConnection: TrackingConnectionStatus.error,
        trackingError: 'customer.activity.tracking.auth_error',
      );
      return;
    }

    try {
      await _trackingSocket.connect(
        orderId: orderId,
        accessToken: token,
        onConnected: () {
          if (_activeTrackingOrderId == orderId) {
            _snapshotFallback?.cancel();
            _snapshotFallback = null;
            unawaited(_loadTrackingSnapshot(orderId));
          }
        },
        onEvent: _handleTrackingEvent,
        onConnectionChanged: (connected) {
          if (_activeTrackingOrderId != orderId) return;
          if (connected) {
            _snapshotFallback?.cancel();
            _snapshotFallback = null;
            _updateLoadedState(
              trackingConnection: TrackingConnectionStatus.connected,
              trackingError: null,
            );
            _startStaleTimer();
          } else {
            _updateLoadedState(
              trackingConnection: TrackingConnectionStatus.reconnecting,
            );
            _startSnapshotFallback(orderId);
          }
        },
        onError: (_) {
          if (_activeTrackingOrderId == orderId) {
            _updateLoadedState(
              trackingError: 'customer.activity.tracking.connection_error',
            );
          }
        },
      );
      _startSnapshotFallback(orderId);
    } catch (_) {
      _updateLoadedState(
        trackingConnection: TrackingConnectionStatus.error,
        trackingError: 'customer.activity.tracking.connection_error',
      );
      _startSnapshotFallback(orderId);
    }
  }

  Future<void> _loadTrackingSnapshot(int orderId) async {
    try {
      final snapshot = await _trackingApi.getCurrent(orderId);
      if (snapshot.orderId != orderId ||
          _activeTrackingOrderId != orderId ||
          isClosed) {
        return;
      }
      _mergeSnapshot(snapshot);
    } catch (_) {
      if (isClosed || _activeTrackingOrderId != orderId) return;
      _updateLoadedState(
        trackingError: 'customer.activity.tracking.snapshot_error',
      );
      final currentState = state;
      if (currentState is OrderTrackingLoaded &&
          currentState.trackingConnection ==
              TrackingConnectionStatus.reconnecting) {
        _startSnapshotFallback(orderId);
      }
    }
  }

  void _mergeSnapshot(CurrentTracking snapshot) {
    final previous = _currentTracking;
    final hasPreviousForOrder = previous?.orderId == snapshot.orderId;
    final snapshotLocation = snapshot.location;
    final previousLocation = hasPreviousForOrder ? previous?.location : null;
    final retainedLocation =
        previousLocation != null &&
            (snapshotLocation == null ||
                snapshotLocation.sequence < previousLocation.sequence)
        ? previousLocation
        : snapshotLocation;

    final status =
        (hasPreviousForOrder && previous?.status == 'ENDED') ||
            snapshot.status == 'ENDED'
        ? 'ENDED'
        : retainedLocation != null
        ? 'ACTIVE'
        : snapshot.status;
    _currentTracking = CurrentTracking(
      orderId: snapshot.orderId,
      status: status,
      stale: snapshot.stale,
      location: retainedLocation,
      serverTime: snapshot.serverTime,
      endReason: hasPreviousForOrder ? previous?.endReason : null,
    );
    if (status == 'ENDED') {
      unawaited(_endTracking());
    }
    final loadedState = state;
    final connection = loadedState is OrderTrackingLoaded
        ? loadedState.trackingConnection
        : TrackingConnectionStatus.idle;
    _updateLoadedState(
      tracking: _currentTracking,
      trackingConnection: status == 'ENDED'
          ? TrackingConnectionStatus.ended
          : connection,
      trackingError: null,
    );
  }

  void _handleTrackingEvent(TrackingEvent event) {
    if (event.orderId != _activeTrackingOrderId) return;

    if (event.type == 'LOCATION_UPDATED' && event.location != null) {
      final previous = _currentTracking;
      final current = previous != null && previous.orderId == event.orderId
          ? previous
          : CurrentTracking(
              orderId: event.orderId,
              status: 'NOT_STARTED',
              stale: false,
              location: null,
              serverTime: null,
            );
      if (!current.shouldApply(event.location!)) return;
      _currentTracking = current.copyWith(
        status: 'ACTIVE',
        stale: false,
        location: event.location,
      );
      _updateLoadedState(
        tracking: _currentTracking,
        trackingConnection: TrackingConnectionStatus.connected,
        trackingError: null,
      );
      _startStaleTimer();
      return;
    }

    if (event.type == 'TRACKING_ENDED') {
      final current = _currentTracking?.orderId == event.orderId
          ? _currentTracking
          : null;
      _currentTracking = CurrentTracking(
        orderId: event.orderId,
        status: 'ENDED',
        stale: false,
        location: current?.location,
        serverTime: current?.serverTime,
        endReason: event.reason,
      );
      _updateLoadedState(
        tracking: _currentTracking,
        trackingConnection: TrackingConnectionStatus.ended,
        trackingError: null,
      );
      unawaited(_endTracking());
    }
  }

  void _startSnapshotFallback(int orderId) {
    _snapshotFallback?.cancel();
    _snapshotFallback = Timer.periodic(const Duration(seconds: 45), (_) {
      if (_activeTrackingOrderId == orderId) {
        unawaited(_loadTrackingSnapshot(orderId));
      }
    });
  }

  void _startStaleTimer() {
    _staleTimer?.cancel();
    _staleTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (_currentTracking != null) {
        _updateLoadedState(tracking: _currentTracking);
      }
    });
  }

  Future<void> _endTracking() async {
    _snapshotFallback?.cancel();
    _snapshotFallback = null;
    _staleTimer?.cancel();
    _staleTimer = null;
    _activeTrackingOrderId = null;
    await _trackingSocket.disconnect();
  }

  void _updateLoadedState({
    CurrentTracking? tracking,
    TrackingConnectionStatus? trackingConnection,
    String? trackingError,
  }) {
    if (isClosed) return;
    final currentState = state;
    if (currentState is! OrderTrackingLoaded) return;
    emit(
      currentState.copyWith(
        tracking: tracking,
        trackingConnection: trackingConnection,
        trackingError: trackingError,
      ),
    );
  }

  Future<void> confirmCompletion(int orderId) async {
    final currentState = state;
    if (currentState is! OrderTrackingLoaded || currentState.isConfirming) {
      return;
    }

    emit(currentState.copyWith(isConfirming: true, actionError: null));
    try {
      await _apiService.confirmOrderCompletion(orderId);
      final updatedOrder = await _apiService.getOrderDetail(orderId);
      await _endTracking();
      emit(
        OrderTrackingLoaded(
          updatedOrder,
          isConfirming: false,
          isConfirmSuccess: true,
          tracking: _currentTracking,
          trackingConnection: _currentTracking?.status == 'ENDED'
              ? TrackingConnectionStatus.ended
              : TrackingConnectionStatus.idle,
        ),
      );
    } catch (e) {
      emit(
        currentState.copyWith(isConfirming: false, actionError: e.toString()),
      );
    }
  }

  @override
  Future<void> close() async {
    await _endTracking();
    return super.close();
  }
}
