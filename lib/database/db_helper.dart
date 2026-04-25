import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  static Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'mycampus.db');
    await deleteDatabase(path);
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            nim TEXT PRIMARY KEY,
            nama TEXT,
            prodi TEXT,
            kelas TEXT,
            tahun_masuk TEXT,
            password TEXT,
            image_path TEXT
          )
        ''');
      },
    );
  }

  // Insert user
  static Future<int> insertUser(User user) async {
    final db = await database;
    try {
      return await db.insert(
        'users',
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('Error inserting user: $e');
      return -1;
    }
  }

  // Get user by NIM
  static Future<User?> getUser(String nim) async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'users',
        where: 'nim = ?',
        whereArgs: [nim],
      );

      if (maps.isNotEmpty) {
        return User.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting user: ');
      print("GET USER: $nim");
      return null;
    }
  }

  // Get all users
  static Future<List<User>> getAllUsers() async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query('users');
      return List.generate(maps.length, (i) => User.fromMap(maps[i]));
    } catch (e) {
      print('Error getting all users: ');
      return [];
    }
  }

  // Login user
  static Future<User?> loginUser(String nim, String password) async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'users',
        where: 'nim = ? AND password = ?',
        whereArgs: [nim, password],
      );

      if (maps.isNotEmpty) {
        return User.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error logging in user: ');
      return null;
    }
  }

  // Update user
  static Future<int> updateUser(User user) async {
    final db = await database;
    try {
      return await db.update(
        'users',
        user.toMap(),
        where: 'nim = ?',
        whereArgs: [user.nim],
      );
    } catch (e) {
      print('Error updating user: ');
      return -1;
    }
  }

  // Delete user
  static Future<int> deleteUser(String nim) async {
    final db = await database;
    try {
      return await db.delete(
        'users',
        where: 'nim = ?',
        whereArgs: [nim],
      );
    } catch (e) {
      print('Error deleting user: ');
      return -1;
    }
  }

  // Check if user exists
  static Future<bool> userExists(String nim) async {
    final user = await getUser(nim);
    return user != null;
  }
}
