import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:nao/models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'users.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE,
            password TEXT
          )
        ''');
      },
    );
  }

  //CREATE USER
  Future<int> registerUser(User user) async {
    final db = await database;

    try {
      return await db.insert('users', user.toMap());
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw Exception('Username already exists');
      }
      throw Exception('Database error: $e');
    }
  }

  //GET SINGLE USER
  Future<User?> getUser(String username) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );

    if (result.isEmpty) return null;

    return User.fromMap(result.first);
  }

  //GET ALL USERS
  Future<List<User>> getAllUsers() async {
    final db = await database;

    final result = await db.query('users');

    return result.map((e) => User.fromMap(e)).toList();
  }

  //DELETE USER
  Future<void> deleteUser(String username) async {
    final db = await database;

    await db.delete(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
  }

  //UPDATE USER PASSWORD (still raw for now, we’ll upgrade later)
  Future<void> updateUserPassword(String username, String newPassword) async {
    final db = await database;

    await db.update(
      'users',
      {'password': newPassword},
      where: 'username = ?',
      whereArgs: [username],
    );
  }

  //CLOSE DB
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}