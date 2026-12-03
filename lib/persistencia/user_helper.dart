import 'package:sqflite/sqflite.dart';
import '../models/user.dart';
import 'database_helper.dart';

class UserHelper {
  static const String tableName = 'users';
  static const String idColumn = 'id';
  static const String nameColumn = 'name';
  static const String emailColumn = 'email';
  static const String passwordColumn = 'password';

  static String get createScript =>
      'create table $tableName ('
      '$idColumn INTEGER primary key autoincrement,'
      '$nameColumn TEXT not null,'
      '$emailColumn TEXT not null unique,'
      '$passwordColumn TEXT not null'
      ');';

  // Salva retorna id
  Future<int> save(User user) async {
    final Database? db = await DatabaseHelper().db;
    if (db == null) return 0;
    return await db.insert(tableName, user.toMap());
  }

  // get by email
  Future<User?> findByEmail(String email) async {
    final Database? db = await DatabaseHelper().db;
    if (db == null) return null;

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: '$emailColumn = ?',
      whereArgs: [email],
    );

    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  // get by id
  Future<User?> findById(int id) async {
    final Database? db = await DatabaseHelper().db;
    if (db == null) return null;

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: '$idColumn = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }
}