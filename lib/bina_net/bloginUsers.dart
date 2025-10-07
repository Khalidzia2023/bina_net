import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bdb_helper.dart';
import 'buser_model.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _dbHelper = DatabaseHelper();
  List<BUserModel> _users = [];
  String? _loggedInEmail;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token'); // example: logged_in_user@email.com
    String? email;
    if (token != null && token.contains('logged_in_')) {
      email = token.replaceFirst('logged_in_', '');
    }

    final users = await _dbHelper.getAllUsers();
    setState(() {
      _loggedInEmail = email;
      _users = users;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Users'),
      ),
      body: _users.isEmpty
          ? const Center(child: Text('No users found'))
          : ListView.builder(
        itemCount: _users.length,
        itemBuilder: (context, index) {
          final user = _users[index];
          final isLoggedInUser = user.email == _loggedInEmail;

          return Card(
            color: isLoggedInUser ? Colors.blue[50] : null,
            child: ListTile(
              leading: CircleAvatar(
                backgroundImage: user.profile.isNotEmpty
                    ? NetworkImage(user.profile)
                    : const AssetImage('assets/default_avatar.png')
                as ImageProvider,
              ),
              title: Text("${user.firstName} ${user.lastName}"),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Email: ${user.email}"),
                  Text("Phone: ${user.phone}"),
                ],
              ),
              trailing: isLoggedInUser
                  ? const Icon(Icons.verified, color: Colors.green)
                  : null,
            ),
          );
        },
      ),
    );
  }
}
