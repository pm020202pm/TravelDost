import 'package:flutter/material.dart';
import 'package:travel_dost/Chat/models/message_model.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_functions.dart';
import '../../encryption.dart';

class MessageCard extends StatelessWidget {
  MessageCard({super.key, required this.msg});
  final MessageModel msg;

  @override
  Widget build(BuildContext context) {
    bool isMe = msg.senderId.toString() == savedUser.id.toString();
    String msgTime = formatTimestamp(msg.timestamp);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(left: isMe ? 70 : 8, right: isMe ? 8 : 70),
        child: FutureBuilder<String>(
          future: Encryption.decryptMessage(msg.encryptedAESKey, msg.messageText, msg.iv),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            } else if (snapshot.hasError || !snapshot.hasData) {
              return Container(
                  margin: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isMe ? Colors.green.shade200 : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text("Error!", style: TextStyle(color: Colors.red)),
                    ],
                  )
              );
            }
            return Container(
              margin: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isMe ? Colors.green.shade700 : Colors.grey.shade700,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Text(snapshot.data!, style: TextStyle(fontSize: 16, color: Colors.white)), // Decrypted text
                  Text(msgTime.toLowerCase(), style: TextStyle(fontSize: 10, color: Colors.grey.shade300)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}