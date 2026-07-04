import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:travel_dost/api.dart';
import 'package:travel_dost/encryption.dart';
import 'Login/services/login_services.dart';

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

  Future<void> sendMessage(String chatId, String senderId, String receiverId, String message, String encryptedAESKey, String iv) async {
    if (socket.connected) {
      socket.emit("send_message", {
        "chatId": chatId,
        "senderId": senderId,
        "receiverId": receiverId,
        "message": message,
        "encryptedAESKey": encryptedAESKey,
        "iv": iv
      });
    } else {
      if(kDebugMode){
        print("⚠️ Message not sent. WebSocket is disconnected.");
      }
    }
  }

  void listenToMessages(Function(dynamic) callback) {
    socket.on("receive_message", (data) {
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
