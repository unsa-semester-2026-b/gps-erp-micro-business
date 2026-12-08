import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../core/app_config.dart';

class WsEvent {
  final String type;
  final Map<String, dynamic> payload;

  WsEvent({required this.type, required this.payload});
}

class WsService {
  WebSocketChannel? _channel;
  StreamSubscription? _sub;
  final _controller = StreamController<WsEvent>.broadcast();

  Stream<WsEvent> get events => _controller.stream;

  void connect(String token) {
    disconnect();
    try {
      final uri = Uri.parse(AppConfig.wsUrl(token));
      _channel = WebSocketChannel.connect(uri);
      _sub = _channel!.stream.listen(
        (raw) {
          try {
            final map = jsonDecode(raw.toString()) as Map<String, dynamic>;
            _controller.add(WsEvent(
              type: map['type'] as String? ?? '',
              payload: Map<String, dynamic>.from(map['payload'] as Map? ?? {}),
            ));
          } catch (_) {}
        },
        onError: (_) {},
        cancelOnError: false,
      );
    } catch (_) {}
  }

  void disconnect() {
    _sub?.cancel();
    _sub = null;
    _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    disconnect();
    _controller.close();
  }
}
