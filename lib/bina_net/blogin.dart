import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bdb_helper.dart';
import 'bnav_pages.dart';
import 'bsignup.dart';

class BLoginScreen extends StatefulWidget {
  const BLoginScreen({super.key});

  @override
  State<BLoginScreen> createState() => _BLoginScreenState();
}

class _BLoginScreenState extends State<BLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _dbHelper = DatabaseHelper();

  void _login() async {
    final user = await _dbHelper.getUserByEmail(_email.text.trim());
    if (user != null && user.password == _password.text.trim()) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', 'logged_in_${user.email}');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const BNavigationScreen()),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Invalid credentials')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'Email')),
            TextField(
                controller: _password,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _login, child: const Text('Login')),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => BSignupScreen()));
              },
              child: const Text("Don’t have an account? Sign up"),
            ),
          ],
        ),
      ),
    );
  }
}
