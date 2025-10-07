import 'package:flutter/material.dart';
import 'bdb_helper.dart';
import 'buser_model.dart';

class BSignupScreen extends StatefulWidget {
  const BSignupScreen({super.key});

  @override
  State<BSignupScreen> createState() => _BSignupScreenState();
}

class _BSignupScreenState extends State<BSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbHelper = DatabaseHelper();

  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _profile = TextEditingController();

  void _signup() async {
    if (_formKey.currentState!.validate()) {
      final user = BUserModel(
        firstName: _first.text,
        lastName: _last.text,
        email: _email.text,
        password: _password.text,
        phone: _phone.text,
        profile: _profile.text,
      );

      await _dbHelper.insertUser(user);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User registered successfully!')),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Signup")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                  controller: _first,
                  decoration: const InputDecoration(labelText: 'First Name')),
              TextFormField(
                  controller: _last,
                  decoration: const InputDecoration(labelText: 'Last Name')),
              TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(labelText: 'Email')),
              TextFormField(
                  controller: _password,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true),
              TextFormField(
                  controller: _phone,
                  decoration:
                  const InputDecoration(labelText: 'Phone Number')),
              TextFormField(
                  controller: _profile,
                  decoration: const InputDecoration(
                      labelText: 'Profile Picture URL (optional)')),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _signup, child: const Text('Signup')),
            ],
          ),
        ),
      ),
    );
  }
}
