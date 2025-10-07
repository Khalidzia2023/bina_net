import 'package:flutter/material.dart';
import 'bdb_helper.dart';
import 'blogin.dart';
import 'bloginUsers.dart';
import 'bsignup.dart';
import 'buser_model.dart';

class BProfileScreen extends StatefulWidget {
  const BProfileScreen({super.key});

  @override
  State<BProfileScreen> createState() => _BProfileScreenState();
}

class _BProfileScreenState extends State<BProfileScreen> {
  final _dbHelper = DatabaseHelper();
  BUserModel? _user;

  Future<void> _loadUser() async {
    final users = await _dbHelper.getAllUsers();
    if (users.isNotEmpty) {
      setState(() {
        _user = users.last;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile"),
      actions: [
        GestureDetector(
          onTap: (){
            Navigator.push(context, MaterialPageRoute(builder: (context) => UsersScreen()));

          },
          child: Container(
            height: 46, width: 46,
            decoration: BoxDecoration(
              color: Colors.deepOrange,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.navigation_outlined),
          ),
        ),
        SizedBox(width: 10,)
      ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(onPressed: (){
        Navigator.push(context, MaterialPageRoute(builder: (context) => BLoginScreen()));

      }, child: Icon(Icons.logout),),
      body: _user == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundImage: _user!.profile.isNotEmpty
                  ? NetworkImage(_user!.profile)
                  : const AssetImage('assets/default_avatar.png')
              as ImageProvider,
              radius: 50,
            ),
            const SizedBox(height: 20),
            Text("Name: ${_user!.firstName} ${_user!.lastName}"),
            Text("Email: ${_user!.email}"),
            Text("Phone: ${_user!.phone}"),
          ],
        ),
      ),
    );
  }
}
