import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/api_client.dart';

class ChatProvider extends ChangeNotifier {
  WebSocketChannel? _channel;
  final List<Map<String, dynamic>> _messages = [];
  bool _connected = false;
  Timer? _pingTimer;
  String? _currentBookingId;

  List<Map<String, dynamic>> get messages =>
      List.unmodifiable(_messages);
  bool get connected => _connected;

  static const String _wsBase =
      'wss://goalong-api-pbmdnyohaq-el.a.run.app/api/v1/chat/ws';

  Future<void> connect(String bookingId) async {
    if (_currentBookingId == bookingId && _connected) return;
    disconnect();
    _currentBookingId = bookingId;
    final token = Supabase.instance.client
        .auth.currentSession?.accessToken ?? 'placeholder';
    final uri = Uri.parse('$_wsBase/$bookingId?token=$token');
    try {
      _channel = WebSocketChannel.connect(uri);
      _channel!.stream.listen(
        (msg) {
          final data = jsonDecode(msg as String) as Map<String, dynamic>;
          if (data['content'] != 'ping') {
            _messages.add(data);
            notifyListeners();
          }
        },
        onDone: () {
          _connected = false;
          notifyListeners();
          Future.delayed(const Duration(seconds: 3),
              () => connect(bookingId));
        },
        onError: (_) {
          _connected = false;
          notifyListeners();
        },
      );
      _connected = true;
      _pingTimer = Timer.periodic(
        const Duration(seconds: 25),
        (_) => _channel?.sink.add(jsonEncode({'content': 'ping'})),
      );
      await loadHistory(bookingId);
      notifyListeners();
    } catch (_) {
      _connected = false;
    }
  }

  void sendMessage(String content) {
    if (content.trim().isEmpty) return;
    _channel?.sink.add(jsonEncode({'content': content.trim()}));
    _messages.add({
      'content': content.trim(),
      'sender_id': 'me',
      'is_mine': true,
      'created_at': DateTime.now().toIso8601String(),
    });
    notifyListeners();
  }

  Future<void> loadHistory(String bookingId) async {
    try {
      final r = await ApiClient.instance
          .get('/chat/$bookingId/history');
      final list =
          (r.data['data'] as List?) ?? (r.data['messages'] as List?) ?? [];
      _messages.clear();
      _messages.addAll(list.cast<Map<String, dynamic>>());
      notifyListeners();
    } catch (_) {}
  }

  Future<void> markAsRead(String bookingId) async {
    try {
      await ApiClient.instance.put('/chat/$bookingId/read');
    } catch (_) {}
  }

  void disconnect() {
    _pingTimer?.cancel();
    _channel?.sink.close();
    _channel = null;
    _connected = false;
    _messages.clear();
    _currentBookingId = null;
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
