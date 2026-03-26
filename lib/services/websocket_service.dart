import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  WebSocketChannel? channel;

  void connect(String deviceToken, Function(Map<String, dynamic>) onMessage) {
    final url = "ws://localhost:8080/ws?deviceToken=$deviceToken";

    debugPrint("Connecting WebSocket → $url");

    channel = WebSocketChannel.connect(Uri.parse(url));

    channel!.stream.listen(
      (event) {
        debugPrint("WebSocket message: $event");

        /// ✅ FIX HERE
        final data = jsonDecode(event) as Map<String, dynamic>;

        onMessage(data);
      },
      onError: (error) {
        debugPrint("WebSocket error: $error");
      },
    );
  }
}