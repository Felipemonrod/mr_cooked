import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import 'user_helper.dart'; 

class RejectedHelper {
  static const String tableName = 'rejected';
  static const String idColumn = 'id';
  static const String userIdColumn = 'user_id'; 

  static String get createScript =>
      'create table $tableName ('
      '$idColumn TEXT not null,'                       
      '$userIdColumn INTEGER not null,'                
      'primary key ($idColumn, $userIdColumn),'        
      'foreign key ($userIdColumn) references '        
      '${UserHelper.tableName}(${UserHelper.idColumn})'
      ');';

  

  Future<void> save(String mealId, int userId) async {
    final Database? db = await DatabaseHelper().db;
    if (db == null) return;

    await db.insert(
      tableName,
      {idColumn: mealId, userIdColumn: userId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // Meals já rejeitadas pelo usuario
  Future<Set<String>> getIds(int userId) async {
    final Database? db = await DatabaseHelper().db;
    Set<String> ids = {};
    if (db == null) return ids;

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: '$userIdColumn = ?',
      whereArgs: [userId],
    );
    for (var map in maps) {
      ids.add(map[idColumn]);
    }
    return ids;
  }
}