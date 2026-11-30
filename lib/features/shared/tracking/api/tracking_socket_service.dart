import 'dart:convert';
import 'dart:async';

import 'package:fixhome/common/network/api_constants.dart';
import 'package:fixhome/core/storage/storage.dart';
import 'package:fixhome/features/shared/tracking/model/tracking_models.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

class TrackingSocketService {
  StompClient? _client;
  StompUnsubscribe? _unsubscribe;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  int _connectionGeneration = 0;
  int? _orderId;
  bool _shouldReconnect = false;
  String? _fallbackAccessToken;
  void Function()? _onConnected;
  void Function(TrackingEvent event)? _onEvent;
  void Function(bool connected)? _onConnectionChanged;
  void Function(Object error)? _onError;

  Future<void> connect({
    required int orderId,
    required String accessToken,
    required void Function() onConnected,
    required void Function(TrackingEvent event) onEvent,
    required void Function(bool connected) onConnectionChanged,
    required void Function(Object error) onError,
  }) async {
    await disconnect();
    _orderId = orderId;
    _fallbackAccessToken = accessToken;
    _onConnected = onConnected;
    _onEvent = onEvent;
    _onConnectionChanged = onConnectionChanged;
    _onError = onError;
    _shouldReconnect = true;
    _reconnectAttempt = 0;
    await _openConnection();
  }

  Future<void> _openConnection() async {
    if (!_shouldReconnect) return;
    final orderId = _orderId;
    if (orderId == null) return;

    String? accessToken;
    try {
      accessToken = await Storage.getAccessToken();
    } catch (error) {
      _onError?.call(error);
      accessToken = _fallbackAccessToken;
    }
    accessToken ??= _fallbackAccessToken;
    if (accessToken == null || accessToken.isEmpty) {
      _onError?.call(StateError('Missing access token'));
      _scheduleReconnect();
      return;
    }
    if (!_shouldReconnect || _orderId != orderId) return;

    final generation = ++_connectionGeneration;
    late final StompClient client;
    client = StompClient(
      config: StompConfig(
        url: _webSocketUrl,
        reconnectDelay: Duration.zero,
        connectionTimeout: const Duration(seconds: 15),
        heartbeatIncoming: const Duration(seconds: 10),
        heartbeatOutgoing: const Duration(seconds: 10),
        stompConnectHeaders: {'Authorization': 'Bearer $accessToken'},
        onConnect: (_) {
          if (!_shouldReconnect || generation != _connectionGeneration) return;
          _reconnectTimer?.cancel();
          _reconnectTimer = null;
          _reconnectAttempt = 0;
          _unsubscribe?.call();
          _unsubscribe = client.subscribe(
            destination: '/user/queue/orders/$orderId/tracking',
            callback: (frame) {
              final body = frame.body;
              if (body == null) return;
              try {
                final decoded = jsonDecode(body);
                if (decoded is! Map<String, dynamic>) {
                  throw const FormatException('Invalid tracking event');
                }
                final event = TrackingEvent.fromJson(decoded);
                if (event.orderId == orderId) _onEvent?.call(event);
              } catch (error) {
                _onError?.call(error);
              }
            },
          );
          _onConnectionChanged?.call(true);
          _onConnected?.call();
        },
        onWebSocketError: (error) {
          if (generation != _connectionGeneration) return;
          _onError?.call(error);
          _scheduleReconnect();
        },
        onWebSocketDone: () {
          if (generation == _connectionGeneration) _scheduleReconnect();
        },
        onStompError: (frame) {
          if (generation != _connectionGeneration) return;
          _onError?.call(
            StateError(frame.headers['message'] ?? 'STOMP error'),
          );
          _scheduleReconnect();
        },
      ),
    );

    _client = client;
    client.activate();
  }

  void _scheduleReconnect() {
    if (!_shouldReconnect || _reconnectTimer != null) return;
    _onConnectionChanged?.call(false);

    const delays = [1, 2, 4, 8, 15, 30];
    final delayIndex = _reconnectAttempt < delays.length
        ? _reconnectAttempt
        : delays.length - 1;
    final delay = delays[delayIndex];
    _reconnectAttempt++;
    final client = _client;
    _client = null;
    _unsubscribe?.call();
    _unsubscribe = null;
    _reconnectTimer = Timer(Duration(seconds: delay), () {
      _reconnectTimer = null;
      unawaited(_openConnection());
    });
    client?.deactivate();
  }

  Future<void> disconnect() async {
    _shouldReconnect = false;
    _connectionGeneration++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _unsubscribe?.call();
    _unsubscribe = null;
    final client = _client;
    _client = null;
    client?.deactivate();
    _orderId = null;
    _fallbackAccessToken = null;
    _onConnected = null;
    _onEvent = null;
    _onConnectionChanged = null;
    _onError = null;
  }

  String get _webSocketUrl {
    final baseUri = Uri.parse(ApiConstants.baseUrl);
    return baseUri
        .replace(
          scheme: baseUri.scheme == 'https' ? 'wss' : 'ws',
          path: '/ws-tracking',
          query: null,
          fragment: null,
        )
        .toString();
  }
}
