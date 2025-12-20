import 'package:flutter/material.dart';

class ReceiverChat extends StatefulWidget {
  const ReceiverChat({super.key});

  @override
  State<ReceiverChat> createState() => _ReceiverChatState();
}

class _ReceiverChatState extends State<ReceiverChat> {
  final TextEditingController _messageController = TextEditingController();

  final List<Map<String, dynamic>> _messages = [
    {'text': 'Hi, I saw your blood request!', 'isReceiver': false},
    {'text': 'Yes, I need A+ blood urgently.', 'isReceiver': true},
    {'text': 'I am available to donate today.', 'isReceiver': false},
    {'text': 'Thank you so much! Can we meet at Shifa Hospital?', 'isReceiver': true},
  ];

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    setState(() {
      _messages.add({
        'text': _messageController.text.trim(),
        'isReceiver': true, // ✅ Receiver sending message
      });
    });

    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    const redTheme = Color(0xFFE53935);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chat with Donor',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: redTheme,
      ),

      body: Column(
        children: [
          // Chat messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isReceiver = message['isReceiver'] as bool;

                return Align(
                  alignment: isReceiver
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isReceiver ? redTheme : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      message['text'],
                      style: TextStyle(
                        color: isReceiver ? Colors.white : Colors.black,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Message input
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send, color: redTheme),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
