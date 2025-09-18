import 'package:flutter/material.dart';
import 'package:flutter_chat_app/styles/styles.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter_chat_app/my_app.dart';
import 'package:flutter_chat_app/utilities/network.dart';

class OneToOneChat extends StatefulWidget {
  final String receiverId;

  const OneToOneChat({Key? key, required this.receiverId}) : super(key: key);

  @override
  State<OneToOneChat> createState() => _OneToOneChatState();
}

class _OneToOneChatState extends State<OneToOneChat> {
  late IO.Socket socket;
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> messages = [];

  late final String senderId;
  late final String receiverId;

  @override
  void initState() {
    super.initState();
    senderId = MyApp.userId!;
    receiverId = widget.receiverId;

    _fetchMessages();
    _connectSocket();

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    socket.dispose();
    super.dispose();
  }

  Future<void> _fetchMessages() async {
    final url = '${dotenv.env['API_URL']}api/chat/messages/$receiverId';
    debugPrint("📩 Fetching messages from: $url");

    try {
      final response = await ChatGetService(url).data();

      if (response is List && response.length >= 2 && response[0] == 200) {
        final data = response[1];
        if (data['messages'] is List) {
          setState(() {
            messages = (data['messages'] as List)
                .cast<Map<String, dynamic>>()
                .map(
                  (msg) => {
                    'sender': msg['sender']['_id'],
                    'receiver': msg['receiver']['_id'],
                    'content': msg['content'] ?? '',
                    'timestamp':
                        msg['timestamp'] ?? DateTime.now().toIso8601String(),
                  },
                )
                .toList()
                .reversed
                .toList(); // 👈 reverse so last message shows at bottom
          });
          _scrollToBottom();
        }
      }
    } catch (e) {
      debugPrint('❌ Error fetching messages: $e');
    }
  }

  /// Connect socket.io
  void _connectSocket() {
    final url = dotenv.env['API_URL'];

    socket = IO.io(
      url,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setQuery({"userId": senderId})
          .build(),
    );

    socket.onConnect((_) {
      debugPrint("✅ Connected to socket server");
    });

    socket.on("newMessage", (data) {
      if (mounted) {
        setState(() {
          messages.insert(0, {
            "sender": data["sender"],
            "receiver": data["receiver"],
            "content": data["content"] ?? "",
            "timestamp": data["timestamp"] ?? DateTime.now().toIso8601String(),
          });
        });
        _scrollToBottom();
      }
    });

    socket.onDisconnect((_) {
      debugPrint("❌ Disconnected from socket server");
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final payload = {
      "sender": senderId,
      "receiver": receiverId,
      "content": text,
    };

    final apiUrl = '${dotenv.env['API_URL']}api/chat/send';

    try {
      final response = await ChatPostService(apiUrl, payload).data();
      debugPrint("📤 API send response: $response");

      if (response is List && response.length >= 2 && response[0] == 200) {
        setState(() {
          messages.insert(0, {
            "sender": senderId,
            "receiver": receiverId,
            "content": text,
            "timestamp": DateTime.now().toIso8601String(),
          });
        });

        // Emit to socket
        socket.emit("sendMessage", payload);

        _controller.clear();
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint("❌ Error sending message: $e");
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0, // 👈 since reverse:true, 0 is bottom
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        title: Text("Chat", style: TextStyles.appBar(context)),
        backgroundColor: const Color.fromARGB(255, 245, 154, 19),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: messages.isEmpty
                  ? const Center(child: Text("No messages yet"))
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: messages.length,
                      reverse: true, // 👈 important
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final isSent = message['sender'] == senderId;

                        return Align(
                          alignment: isSent
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSent
                                  ? Colors.orange[200]
                                  : Colors.grey[300],
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(12),
                                topRight: const Radius.circular(12),
                                bottomLeft: isSent
                                    ? const Radius.circular(12)
                                    : Radius.zero,
                                bottomRight: isSent
                                    ? Radius.zero
                                    : const Radius.circular(12),
                              ),
                            ),
                            child: Text(
                              message['content'],
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: "Type a message",
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
