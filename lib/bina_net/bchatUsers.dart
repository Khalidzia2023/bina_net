import 'package:flutter/material.dart';
import 'bdb_helper.dart';
import 'buser_model.dart';

class BChatDetailScreen extends StatefulWidget {
  final String currentUserEmail;
  final BUserModel otherUser;

  const BChatDetailScreen({
    super.key,
    required this.currentUserEmail,
    required this.otherUser,
  });

  @override
  State<BChatDetailScreen> createState() => _BChatDetailScreenState();
}

class _BChatDetailScreenState extends State<BChatDetailScreen> {
  final _dbHelper = DatabaseHelper();
  final TextEditingController _msgController = TextEditingController();
  List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final msgs = await _dbHelper.getMessages(
      widget.currentUserEmail,
      widget.otherUser.email,
    );
    setState(() {
      _messages = msgs;
    });
  }

  Future<void> _sendMessage() async {
    if (_msgController.text.trim().isEmpty) return;

    await _dbHelper.insertMessage(
      widget.currentUserEmail,
      widget.otherUser.email,
      _msgController.text.trim(),
    );
    _msgController.clear();
    _loadMessages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("${widget.otherUser.firstName} ${widget.otherUser.lastName}")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMine = msg['senderEmail'] == widget.currentUserEmail;

                return Align(
                  alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isMine ? Colors.blue[200] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(msg['message']),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
