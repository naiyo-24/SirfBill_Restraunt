import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../config/api_constants.dart';
import '../auth_service.dart';

/// Shared WebSocket client for POS, KDS, Waiter, Tables, and Customer QR screens.
class RestaurantWebSocketService {
  RestaurantWebSocketService._();
  static final RestaurantWebSocketService instance = RestaurantWebSocketService._();

  WebSocketChannel? _outletChannel;
  StreamSubscription? _outletSub;
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  String? _currentOutletId;
  bool _manualClose = false;

  final _eventController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get events => _eventController.stream;

  static String _wsBaseUrl() {
    final httpBase = ApiConstants.baseUrl.replaceAll(RegExp(r'/+$'), '');
    if (httpBase.startsWith('https://')) {
      return httpBase.replaceFirst('https://', 'wss://');
    }
    return httpBase.replaceFirst('http://', 'ws://');
  }

  Future<void> connectOutlet(String outletId) async {
    if (outletId.isEmpty) return;
    if (_currentOutletId == outletId && _outletChannel != null) return;

    await disconnectOutlet();
    _manualClose = false;
    _currentOutletId = outletId;

    final token = await AuthService.getToken();
    if (token == null || token.isEmpty) return;

    final uri = Uri.parse('${_wsBaseUrl()}/ws/restaurant/$outletId?token=$token');
    try {
      _outletChannel = WebSocketChannel.connect(uri);
      _outletSub = _outletChannel!.stream.listen(
        (raw) {
          if (raw is String) {
            if (raw == 'pong') return;
            try {
              final decoded = jsonDecode(raw);
              if (decoded is Map<String, dynamic>) {
                _eventController.add(decoded);
              }
            } catch (_) {}
          }
        },
        onError: (_) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
      );

      _pingTimer?.cancel();
      _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
        try {
          _outletChannel?.sink.add('ping');
        } catch (_) {}
      });
    } catch (e) {
      debugPrint('[WS] connectOutlet error: $e');
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_manualClose || _currentOutletId == null) return;
    _outletSub?.cancel();
    _outletChannel = null;
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();
    final oid = _currentOutletId!;
    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      if (!_manualClose) connectOutlet(oid);
    });
  }

  Future<void> disconnectOutlet() async {
    _manualClose = true;
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    await _outletSub?.cancel();
    await _outletChannel?.sink.close();
    _outletSub = null;
    _outletChannel = null;
    _currentOutletId = null;
  }

  /// Opens a dedicated public WebSocket for a single Customer QR order.
  static WebSocketChannel connectCustomerOrder(String orderId) {
    final uri = Uri.parse('${_wsBaseUrl()}/ws/customer/orders/$orderId');
    return WebSocketChannel.connect(uri);
  }
}
