import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  WebSocketService._();
  static final instance = WebSocketService._();

  static const _wsUri = 'ws://localhost:8000/ws';

  WebSocketChannel? _channel;
  final _controller = StreamController<Map<String, dynamic>>.broadcast();
  bool _shouldReconnect = false;
  Timer? _reconnectTimer;

  Stream<Map<String, dynamic>> get stream => _controller.stream;

  void connect() {
    debugPrint('websocket: connecting websocket..');
    _shouldReconnect = true;
    _reconnectTimer?.cancel();
    _doConnect();
  }

  void _doConnect() {
    _channel?.sink.close();
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_wsUri));
      _channel!.stream.listen(
        (data) {
          if (data is String) {
            debugPrint('websocket: broadcasting data:\n$data'); 
            try {
              _controller.add(jsonDecode(data) as Map<String, dynamic>);
            } catch (_) {}
          }
        },
        onDone: _onDisconnected,
        onError: (_) => _onDisconnected(),
        cancelOnError: false,
      );
    } catch (_) {
      _onDisconnected();
    }
  }

  void _onDisconnected() {
    debugPrint('websocket: WebSocketService: _onDisconnected()');
    if (!_shouldReconnect) return;
    _reconnectTimer = Timer(const Duration(seconds: 3), _doConnect);
  }

  void disconnect() {
    debugPrint('network: disconnecting websocket..');
    _shouldReconnect = false;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _channel = null;
  }
}
