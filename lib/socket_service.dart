import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:travel_dost/Chat/models/chat_model.dart';
import 'package:travel_dost/Chat/models/message_model.dart';
import 'package:travel_dost/api.dart';

class SocketService {
  late IO.Socket socket;
  void connect(String userId) {
    socket = IO.io(API.SOCKET_URL, IO.OptionBuilder()
        .setTransports(['websocket'])
        .disableAutoConnect()
        .setQuery({'userId': userId})
        .enableReconnection()
        .setReconnectionAttempts(10)
        .setReconnectionDelay(2000)
        .setTimeout(5000)
        .build());

    socket.connect();

    socket.onConnect((_) {
      print("✅ Connected to WebSocket with userId: $userId");
    });

    socket.onDisconnect((_) {
      socket.connect();
    });

    socket.onConnectError((data) => print("⚠️ Connection Error: $data"));
    socket.onError((data) => print("🚨 Socket Error: $data"));
  }

  Future<void> sendMessage({required MessageModel msg, required ChatModel chat}) async {
    if (socket.connected) {

      final encryptedData = msg.encryptedData.toJson();
      encryptedData.remove('decrypted_message');
      final msgJson = msg.toJson();
      msgJson['encrypted_data'] = encryptedData;

      final payload = {
        "chat_id": chat.chatId,
        "fcm": chat.fcmToken,
        "msg": msgJson,
      };
      socket.emit("send_message", payload);
    } else {
      if(kDebugMode){
        print("⚠️ Message not sent. WebSocket is disconnected.");
      }
    }
  }

  void listenToMessages(Function(dynamic) callback) {
    socket.on("receive_message", (data) {
      print("📩 New message received: $data");
      callback(data);
    });
  }

  void disconnect() {
    socket.disconnect();
    if(kDebugMode){
      print("🔌 WebSocket Disconnected");
    }
  }
}
