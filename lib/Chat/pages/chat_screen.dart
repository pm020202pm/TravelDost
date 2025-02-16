// import 'package:flutter/material.dart';
// import 'package:travel_dost/Chat/models/message_model.dart';
// import 'package:travel_dost/Components/Image_card.dart';
// import 'package:travel_dost/constants.dart';
// import 'package:travel_dost/socket_service.dart';
// import '../../misc_widgets.dart';
// import '../models/chat_model.dart';
// import '../services/chat_service.dart';
// import '../widgets/messageCard.dart';
//
// class ChatScreen extends StatefulWidget {
//   final ChatModel chatModel;
//
//   const ChatScreen({Key? key, required this.chatModel,}) : super(key: key);
//
//   @override
//   _ChatScreenState createState() => _ChatScreenState();
// }
//
// class _ChatScreenState extends State<ChatScreen> {
//   final SocketService socketService = SocketService();
//   final ChatService chatService = ChatService();
//   final TextEditingController messageController = TextEditingController();
//   final ScrollController scrollController = ScrollController();
//   List<MessageModel> messages = [];
//   bool isLoading=true;
//   int limit=10;
//   int page=1;
//
//
//
//   @override
//   void initState() {
//     super.initState();
//     socketService.connect(savedUser.id.toString());
//     loadMessages();
//     // setupScrollListener();
//
//
//     // Listen for new messages
//     socketService.listenToMessages((data) {
//       if (mounted) {
//         setState(() {
//           messages.add(MessageModel.fromJson(data));
//         });
//         _scrollToBottom();
//       }
//     });
//   }
//
//   void loadMessages() async {
//     final data = await chatService.getChatMessages(widget.chatModel.chatId.toString(),page,limit);
//
//     if (mounted) {
//       setState(() {
//         messages = data.map<MessageModel>((msg) => MessageModel.fromJson(msg)).toList();
//         isLoading = false;
//       });
//
//       // Scroll to bottom after UI builds
//       WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
//     }
//   }
//
//   void sendMessage() {
//     String message = messageController.text.trim();
//     if (message.isNotEmpty) {
//       MessageModel newMessage = MessageModel(
//         id: 0, // Temporary, will be updated by server
//         chatId: int.parse(widget.chatModel.chatId.toString()),
//         senderId: int.parse(savedUser.id.toString()),
//         receiverId: int.parse(widget.chatModel.userId.toString()),
//         messageText: message,
//         timestamp: DateTime.now().toIso8601String(),
//         status: "sending", // Status before confirmation
//       );
//
//       // Update UI immediately
//       setState(() {
//         messages.add(newMessage);
//       });
//
//       // Send message via WebSocket
//       socketService.sendMessage(widget.chatModel.chatId.toString(), savedUser.id.toString(), widget.chatModel.userId.toString(), message);
//
//       messageController.clear();
//       _scrollToBottom();
//     }
//   }
//
//   void _scrollToBottom() {
//     Future.delayed(Duration(milliseconds: 200), () {
//       if (scrollController.hasClients) {
//         scrollController.animateTo(
//           scrollController.position.maxScrollExtent,
//           duration: Duration(milliseconds: 300),
//           curve: Curves.easeOut,
//         );
//       }
//     });
//   }
//
//   void setupScrollListener() {
//     scrollController.addListener(() async {
//       if (scrollController.position.pixels == scrollController.position.minScrollExtent) {
//         print("Reached top");
//         page++;
//         final data = await chatService.getChatMessages(widget.chatModel.chatId.toString(),page,limit);
//
//         if (mounted) {
//           setState(() {
//             messages.insertAll(0, data.map<MessageModel>((msg) => MessageModel.fromJson(msg)).toList());
//             // messages = data.map<MessageModel>((msg) => MessageModel.fromJson(msg)).toList();
//             isLoading = false;
//           });
//         }
//       }
//     });
//   }
//   @override
//   void dispose() {
//     socketService.socket.off("receive_message"); // Remove WebSocket listener
//     socketService.disconnect(); // Disconnect WebSocket when leaving
//     messageController.dispose();
//     scrollController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     Size size = MediaQuery.of(context).size;
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//           title: Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: [
//               InkWell(
//                 onTap: () => Navigator.pop(context),
//                 child: Row(
//                   children: [
//                     Icon(Icons.arrow_back, color: Colors.grey[800]),
//                     SizedBox(width: 2),
//                     ImageCard(height: 40, width: 40, radius: 30, imageProvider: NetworkImage(widget.chatModel.photoUrl)),
//                   ],
//                 ),
//               ),
//               SizedBox(width: 10),
//               Text(widget.chatModel.name, style: TextStyle(fontSize: 18),),
//             ],
//           ),
//         automaticallyImplyLeading: false,
//       ),
//       body: Column(
//         children: [
//
//           isLoading
//               ? Expanded(child: Center(child: CircularProgressIndicator()))
//               : messages.isEmpty
//               ? Expanded(child: Center(child: Text("No messages yet", style: TextStyle(color: Colors.grey[600]),)))
//               : Expanded(
//             child: NotificationListener(
//               onNotification: (ScrollNotification scrollInfo) {
//                 if (scrollInfo.metrics.pixels == scrollInfo.metrics.minScrollExtent) {
//                   // handleScroll();
//                 }
//                 return false;
//               },
//               child: ListView.builder(
//                 controller: scrollController,
//                 itemCount: messages.length,
//                 itemBuilder: (context, index) {
//                   return MessageCard(msg: messages[index]);
//                 },
//               ),
//             ),
//           ),
//           // Spacer(),
//           if(!isLoading) Container(
//             color: Colors.grey[100],
//             child: Padding(
//               padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10, top: 10),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(30),
//                       child: TextField(
//                         controller: messageController,
//                         onTap: () {
//                           _scrollToBottom();
//                         },
//                         decoration: InputDecoration(
//                           fillColor: Colors.grey[400],
//                           filled: true,
//                           hintText: "Type a message",
//                           hintStyle: TextStyle(color: Colors.grey[900]),
//                           enabledBorder: InputBorder.none,
//                           focusedBorder: InputBorder.none,
//                           contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//                         ),
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: 10),
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.green.shade400,
//                       shape: BoxShape.circle,
//                     ),
//                     child: IconButton(
//                       icon: Icon(Icons.send, color: Colors.black),
//                       onPressed: sendMessage,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//       // floatingActionButton: Container(
//       //   color: Colors.grey[100],
//       //   child: Padding(
//       //     padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10, top: 10),
//       //     child: Row(
//       //       children: [
//       //         Expanded(
//       //           child: ClipRRect(
//       //             borderRadius: BorderRadius.circular(30),
//       //             child: TextField(
//       //               controller: messageController,
//       //               decoration: InputDecoration(
//       //                 fillColor: Colors.grey[300],
//       //                 filled: true,
//       //                 hintText: "Type a message",
//       //                 // border: OutlineInputBorder(
//       //                 //   borderRadius: BorderRadius.circular(30),
//       //                 // ),
//       //                 enabledBorder: InputBorder.none,
//       //                 focusedBorder: InputBorder.none,
//       //                 contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//       //               ),
//       //             ),
//       //           ),
//       //         ),
//       //         SizedBox(width: 10),
//       //         Container(
//       //           decoration: BoxDecoration(
//       //             color: Colors.green.shade400,
//       //             shape: BoxShape.circle,
//       //           ),
//       //           child: IconButton(
//       //             icon: Icon(Icons.send, color: Colors.black),
//       //             onPressed: sendMessage,
//       //           ),
//       //         ),
//       //       ],
//       //     ),
//       //   ),
//       // ),
//       floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:travel_dost/Chat/models/message_model.dart';
import 'package:travel_dost/Components/Image_card.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/socket_service.dart';
import '../models/chat_model.dart';
import '../services/chat_service.dart';
import '../widgets/messageCard.dart';

class ChatScreen extends StatefulWidget {
  final ChatModel chatModel;

  const ChatScreen({Key? key, required this.chatModel}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final SocketService socketService = SocketService();
  final ChatService chatService = ChatService();
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<MessageModel> messages = [];
  bool isLoading = true;
  bool isFetchingMore = false;
  int limit = 10;
  int page = 1;
  bool hasMoreMessages = true;

  @override
  void initState() {
    super.initState();
    socketService.connect(savedUser.id.toString());
    loadMessages();
    socketService.listenToMessages((data) {
      if (mounted) {
        setState(() {
          messages.insert(0, MessageModel.fromJson(data));
        });
      }
    });
  }

  void loadMessages({bool isInitialLoad = true}) async {
    if (!hasMoreMessages || isFetchingMore) {
      return;
    }
    if (!isInitialLoad) {
      setState(() => isFetchingMore = true);
    }

    final data = await chatService.getChatMessages(widget.chatModel.chatId.toString(), page, limit,);

    if (mounted) {
      setState(() {
        if (data.isEmpty) {
          hasMoreMessages = false;
        } else {
          List<MessageModel> newMessages = data.map((msg) => MessageModel.fromJson(msg)).toList();
          messages.addAll(newMessages);
          page++;
        }
        isLoading = false;
        isFetchingMore = false;
      });
    }
  }

  void sendMessage() {
    String message = messageController.text.trim();
    if (message.isNotEmpty) {
      MessageModel newMessage = MessageModel(
        id: 0,
        chatId: int.parse(widget.chatModel.chatId.toString()),
        senderId: int.parse(savedUser.id.toString()),
        receiverId: int.parse(widget.chatModel.userId.toString()),
        messageText: message,
        timestamp: DateTime.now().toIso8601String(),
        status: "sending",
      );
      messages.insert(0, newMessage);
      if(mounted) setState(() {});
      socketService.sendMessage(widget.chatModel.chatId.toString(), savedUser.id.toString(), widget.chatModel.userId.toString(), message,);
      messageController.clear();
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 200), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.minScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }


  @override
  void dispose() {
    socketService.socket.off("receive_message");
    socketService.disconnect();
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Row(
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Row(
                children: [
                  Icon(Icons.arrow_back, color: Colors.grey[800]),
                  SizedBox(width: 2),
                  ImageCard(
                    height: 40,
                    width: 40,
                    radius: 30,
                    imageProvider: NetworkImage(widget.chatModel.photoUrl),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            Text(widget.chatModel.name, style: TextStyle(fontSize: 18)),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          isLoading
              ? Expanded(child: Center(child: CircularProgressIndicator()))
              : messages.isEmpty
              ? Expanded(child: Center(child: Text("No messages yet", style: TextStyle(color: Colors.grey[600]))))
              : Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification scrollInfo) {
                if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent && !isFetchingMore) {
                  loadMessages(isInitialLoad: false);
                }
                return false;
              },
              child: ListView.builder(
                reverse: true,
                controller: scrollController,
                itemCount: messages.length + (isFetchingMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == messages.length && isFetchingMore) {
                    return Center(child: CircularProgressIndicator());
                  }
                  return MessageCard(msg: messages[index]);
                },
              ),
            ),
          ),
          Container(
            color: Colors.grey[100],
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: TextField(
                      controller: messageController,
                      decoration: InputDecoration(
                        fillColor: Colors.grey[400],
                        filled: true,
                        hintText: "Type a message",
                        hintStyle: TextStyle(color: Colors.grey[900]),
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.green.shade400,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(Icons.send, color: Colors.black),
                    onPressed: sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
