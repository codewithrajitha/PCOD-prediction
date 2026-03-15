import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MyChatPage extends StatefulWidget {
  const MyChatPage({
    super.key,
    required this.title,
    required this.doc_id,
    required this.docName,
  });

  final String title;
  final String doc_id;
  final String docName;

  @override
  State<MyChatPage> createState() => _MyChatPageState();
}

class ChatMessage {
  final String messageContent;
  final String messageType;
  final String? timestamp;

  ChatMessage({
    required this.messageContent,
    required this.messageType,
    this.timestamp,
  });
}

class _MyChatPageState extends State<MyChatPage> {
  List<ChatMessage> messages = [];
  TextEditingController te_message = TextEditingController();
  late Timer _timer;
  final ScrollController _scrollController = ScrollController();
  String userName = "";
  bool isTyping = false;

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _fetchMessages();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      _fetchMessages();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _scrollController.dispose();
    te_message.dispose();
    super.dispose();
  }

  Future<void> _loadUserName() async {
    final pref = await SharedPreferences.getInstance();
    setState(() {
      userName = pref.getString("name") ?? "Me";
    });
  }

  Future<void> _fetchMessages() async {
    try {
      final pref = await SharedPreferences.getInstance();
      String baseUrl = pref.getString('url') ?? '';
      String userId = pref.getString("lid") ?? "";

      var response = await http.post(
        Uri.parse('$baseUrl/myapp/ins_and_userviewchat/'),
        body: {
          'from_id': userId,
          'toid': widget.doc_id,
        },
      );

      if (response.statusCode == 200) {
        var jsondata = json.decode(response.body);
        var arr = jsondata["data"] as List;

        List<ChatMessage> loadedMessages = [];

        for (var item in arr) {
          String type = (item['from'].toString() == userId) ? "sender" : "receiver";
          loadedMessages.add(ChatMessage(
            messageContent: item['message'],
            messageType: type,
            timestamp: item['timestamp'],
          ));
        }

        if (mounted) {
          setState(() {
            messages = loadedMessages;
          });
        }

        // Scroll to bottom after loading
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    } catch (e) {
      debugPrint("Error fetching messages: $e");
    }
  }

  Future<void> _sendMessage() async {
    String messageText = te_message.text.trim();
    if (messageText.isEmpty) return;

    setState(() {
      isTyping = false;
    });

    try {
      final pref = await SharedPreferences.getInstance();
      String baseUrl = pref.getString("url") ?? "";
      String userId = pref.getString("lid") ?? "";

      var response = await http.post(
        Uri.parse('$baseUrl/myapp/ins_and_userinschat/'),
        body: {
          'message': messageText,
          'from_id': userId,
          'toid': widget.doc_id,
        },
      );

      te_message.clear();
      _fetchMessages();
    } catch (e) {
      debugPrint("Error sending message: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        elevation: 2,
        backgroundColor: const Color(0xFFDC3545),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.docName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    'Online',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 64,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No messages yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start the conversation',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 20,
              ),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isReceiver = msg.messageType == "receiver";

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: isReceiver
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (isReceiver) ...[
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC3545)
                                .withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 18,
                            color: Color(0xFFDC3545),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth:
                            MediaQuery.of(context).size.width * 0.7,
                          ),
                          decoration: BoxDecoration(
                            color: isReceiver
                                ? Colors.white
                                : const Color(0xFFDC3545),
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: isReceiver
                                  ? const Radius.circular(4)
                                  : const Radius.circular(18),
                              bottomRight: isReceiver
                                  ? const Radius.circular(18)
                                  : const Radius.circular(4),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Text(
                            msg.messageContent,
                            style: TextStyle(
                              fontSize: 15,
                              color: isReceiver
                                  ? Colors.black87
                                  : Colors.white,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                      if (!isReceiver) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC3545)
                                .withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 18,
                            color: Color(0xFFDC3545),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          // Message input area
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.of(context).padding.bottom + 12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: te_message,
                      onChanged: (text) {
                        setState(() {
                          isTyping = text.isNotEmpty;
                        });
                      },
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 15,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC3545),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFDC3545).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: Icon(
                      isTyping ? Icons.send : Icons.send_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: _sendMessage,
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