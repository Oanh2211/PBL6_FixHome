import 'dart:async';
import 'dart:convert';

import 'package:fixhome/common/network/api_constants.dart';
import 'package:fixhome/core/storage/storage.dart';
import 'package:fixhome/features/technician/notification/model/technician_notification_model.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

class WalletDepositNotificationSocket {
  StompClient? _client;
  StompUnsubscribe? _unsubscribe;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  int _connectionGeneration = 0;
  int _operationGeneration = 0;
  bool _shouldReconnect = false;
  void Function(TechnicianNotificationModel notification)? _onNotification;
  void Function(bool connected)? _onConnectionChanged;
  void Function(Object error)? _onError;

  Future<void> connect({
    required void Function(TechnicianNotificationModel notification)
    onNotification,
    required void Function(bool connected) onConnectionChanged,
    required void Function(Object error) onError,
  }) async {
    final operation = ++_operationGeneration;
    await _disconnectCurrent();
    if (operation != _operationGeneration) return;
    _onNotification = onNotification;
    _onConnectionChanged = onConnectionChanged;
    _onError = onError;
    _shouldReconnect = true;
    _reconnectAttempt = 0;
    await _openConnection();
  }

  Future<void> _openConnection() async {
    if (!_shouldReconnect) return;

    String? accessToken;
    try {
      accessToken = await Storage.getAccessToken();
    } catch (error) {
      _onError?.call(error);
      _scheduleReconnect();
      return;
    }
    if (accessToken == null || accessToken.isEmpty) {
      _onError?.call(StateError('Missing access token'));
      _scheduleReconnect();
      return;
    }
    if (!_shouldReconnect) return;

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
            destination: '/user/queue/notifications',
            callback: _handleFrame,
          );
          _onConnectionChanged?.call(true);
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

  void _handleFrame(StompFrame frame) {
    final body = frame.body;
    if (body == null) return;
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map) {
        throw const FormatException('Invalid notification event');
      }
      _onNotification?.call(
        TechnicianNotificationModel.fromJson(
          Map<String, dynamic>.from(decoded),
        ),
      );
    } catch (error) {
      _onError?.call(error);
    }
  }

  void _scheduleReconnect() {
    if (!_shouldReconnect || _reconnectTimer != null) return;
    _onConnectionChanged?.call(false);

    const delays = [1, 2, 4, 8, 15, 30];
    final delayIndex = _reconnectAttempt < delays.length
        ? _reconnectAttempt
        : delays.length - 1;
    _reconnectAttempt++;
    final client = _client;
    _client = null;
    _unsubscribe?.call();
    _unsubscribe = null;
    _reconnectTimer = Timer(Duration(seconds: delays[delayIndex]), () {
      _reconnectTimer = null;
      unawaited(_openConnection());
    });
    client?.deactivate();
  }

  Future<void> disconnect() async {
    _operationGeneration++;
    await _disconnectCurrent();
  }

  Future<void> _disconnectCurrent() async {
    _shouldReconnect = false;
    _connectionGeneration++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _unsubscribe?.call();
    _unsubscribe = null;
    final client = _client;
    _client = null;
    client?.deactivate();
    _onNotification = null;
    _onConnectionChanged = null;
    _onError = null;
  }

  String get _webSocketUrl {
    final baseUri = Uri.parse(ApiConstants.baseUrl);
    return baseUri
        .replace(
          scheme: baseUri.scheme == 'https' ? 'wss' : 'ws',
          path: '/ws',
          query: null,
          fragment: null,
        )
        .toString();
  }
}
