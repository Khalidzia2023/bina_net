import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'buser_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'user_db.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        // Users Table
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            firstName TEXT,
            lastName TEXT,
            email TEXT UNIQUE,
            password TEXT,
            phone TEXT,
            profile TEXT
          )
        ''');

        // Messages Table
        await db.execute('''
          CREATE TABLE messages(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            senderEmail TEXT,
            receiverEmail TEXT,
            message TEXT,
            timestamp TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS messages(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              senderEmail TEXT,
              receiverEmail TEXT,
              message TEXT,
              timestamp TEXT
            )
          ''');
        }
      },
    );
  }

  // ---------------- USERS ----------------

  Future<int> insertUser(BUserModel user) async {
    final db = await database;
    return await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<BUserModel?> getUserByEmail(String email) async {
    final db = await database;
    final res = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (res.isNotEmpty) {
      return BUserModel.fromMap(res.first);
    }
    return null;
  }

  Future<List<BUserModel>> getAllUsers() async {
    final db = await database;
    final res = await db.query('users');
    return res.map((e) => BUserModel.fromMap(e)).toList();
  }

  // ---------------- MESSAGES ----------------

  Future<int> insertMessage(
      String sender, String receiver, String message) async {
    final db = await database;
    return await db.insert('messages', {
      'senderEmail': sender,
      'receiverEmail': receiver,
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Get full chat between 2 users (in both directions)
  Future<List<Map<String, dynamic>>> getMessages(
      String user1, String user2) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT * FROM messages
      WHERE (senderEmail = ? AND receiverEmail = ?)
         OR (senderEmail = ? AND receiverEmail = ?)
      ORDER BY timestamp ASC
    ''', [user1, user2, user2, user1]);
  }

  /// Fetch the last message between current user and all other users
  Future<Map<String, Map<String, dynamic>>> getLastMessages(
      String currentUserEmail) async {
    final db = await database;

    final res = await db.rawQuery('''
      SELECT 
        senderEmail, 
        receiverEmail, 
        message, 
        timestamp
      FROM messages
      WHERE senderEmail = ? OR receiverEmail = ?
      ORDER BY timestamp DESC
    ''', [currentUserEmail, currentUserEmail]);

    final Map<String, Map<String, dynamic>> lastMessages = {};

    for (var msg in res) {
      final sender = msg['senderEmail'] as String?;
      final receiver = msg['receiverEmail'] as String?;
      if (sender == null || receiver == null) continue;

      // Identify "other user" in this chat
      final otherUser = sender == currentUserEmail ? receiver : sender;

      // Only take the most recent message per user
      if (!lastMessages.containsKey(otherUser)) {
        lastMessages[otherUser] = {
          'senderEmail': sender,
          'receiverEmail': receiver,
          'message': msg['message'] ?? '',
          'timestamp': msg['timestamp'] ?? '',
        };
      }
    }

    return lastMessages;
  }

  // ---------------- CLEAR DB ----------------
  Future<void> clearAll() async {
    final db = await database;
    await db.delete('messages');
    await db.delete('users');
  }
}
