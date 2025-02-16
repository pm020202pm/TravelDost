import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:travel_dost/api.dart';

class SocketService {
  late IO.Socket socket;
  void connect(String userId) {
    socket = IO.io(SOCKET_URL, IO.OptionBuilder()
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
      print("❌ Disconnected from WebSocket. Retrying...");
      socket.connect();  // Reconnect on disconnection
    });

    socket.onConnectError((data) => print("⚠️ Connection Error: $data"));
    socket.onError((data) => print("🚨 Socket Error: $data"));
  }

  void sendMessage(String chatId, String senderId, String receiverId, String message) {
    if (socket.connected) {
      socket.emit("send_message", {
        "chatId": chatId,
        "senderId": senderId,
        "receiverId": receiverId,
        "message": message
      });
      print("📤 Message sent: $message");
    } else {
      print("⚠️ Message not sent. WebSocket is disconnected.");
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
    print("🔌 WebSocket Disconnected");
  }
}
