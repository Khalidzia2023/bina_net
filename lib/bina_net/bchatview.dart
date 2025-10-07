import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bchatUsers.dart';
import 'bdb_helper.dart';
import 'buser_model.dart';

class BChatsScreen extends StatefulWidget {
  const BChatsScreen({super.key});

  @override
  State<BChatsScreen> createState() => _BChatsScreenState();
}

class _BChatsScreenState extends State<BChatsScreen> {
  final _dbHelper = DatabaseHelper();
  List<BUserModel> _users = [];
  String? _currentUserEmail;
  Map<String, Map<String, dynamic>> _lastMessages = {};

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    String? email;
    if (token != null && token.contains('logged_in_')) {
      email = token.replaceFirst('logged_in_', '');
    }

    final users = await _dbHelper.getAllUsers();
    final messages = await _dbHelper.getLastMessages(email ?? '');

    setState(() {
      _currentUserEmail = email;
      _users = users.where((u) => u.email != email).toList();
      _lastMessages = messages;
    });
  }

  String _getInitials(String first, String last) {
    return "${first.isNotEmpty ? first[0] : ''}${last.isNotEmpty ? last[0] : ''}".toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: ListView.builder(
        itemCount: _users.length,
        itemBuilder: (context, index) {
          final user = _users[index];
          final lastMsg =
              _lastMessages[user.email]?['message'] ?? 'Tap to start chatting';
          final time = _lastMessages[user.email]?['timestamp'];
          final displayTime = time != null && time.isNotEmpty
              ? TimeOfDay.fromDateTime(DateTime.parse(time)).format(context)
              : TimeOfDay.now().format(context);

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: Text(
                _getInitials(user.firstName, user.lastName),
                style: const TextStyle(color: Colors.black),
              ),
            ),
            title: Text("${user.firstName} ${user.lastName}"),
            subtitle: Text(lastMsg, overflow: TextOverflow.ellipsis),
            trailing: Text(displayTime, style: const TextStyle(fontSize: 12)),

            // 👇 Navigation to chat detail screen
            onTap: () {
              if (_currentUserEmail != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BChatDetailScreen(
                      currentUserEmail: _currentUserEmail!,
                      otherUser: user,
                    ),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}
