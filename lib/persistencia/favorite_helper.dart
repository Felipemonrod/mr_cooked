import 'package:sqflite/sqflite.dart';
import '../models/meal.dart';
import 'database_helper.dart';
import 'user_helper.dart'; 

class FavoriteHelper {
  // Colunas
  static const String tableName = 'favorites';
  static const String idColumn = 'id';
  static const String userIdColumn = 'user_id'; 
  static const String nameColumn = 'name';
  static const String thumbColumn = 'thumb';
  static const String categoryColumn = 'category';
  static const String areaColumn = 'area';

  // Tabela
  static String get createScript =>
      'create table $tableName ('
      '$idColumn TEXT not null,'                       
      '$userIdColumn INTEGER not null,'                
      '$nameColumn TEXT not null,'
      '$thumbColumn TEXT not null,'
      '$categoryColumn TEXT,'
      '$areaColumn TEXT,'
      'primary key ($idColumn, $userIdColumn),'        
      'foreign key ($userIdColumn) references '        
      '${UserHelper.tableName}(${UserHelper.idColumn})'
      ');';

  // Recebe o id do usuario
  Future<void> save(Meal meal, int userId) async {
    final Database? db = await DatabaseHelper().db;
    if (db == null) return;

    final map = meal.toMap();
    map[userIdColumn] = userId;

    await db.insert(
      tableName,
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Acrescenta favorito do usuario
  Future<List<Meal>> getAll(int userId) async {
    final Database? db = await DatabaseHelper().db;
    List<Meal> favorites = [];
    if (db == null) return favorites;

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: '$userIdColumn = ?',
      whereArgs: [userId],
    );
    for (var map in maps) {
      favorites.add(Meal.fromMap(map));
    }
    return favorites;
  }

  // Retira Favoritos do usuario 
  Future<int> delete(String mealId, int userId) async {
    final Database? db = await DatabaseHelper().db;
    if (db == null) return 0;

    return await db.delete(
      tableName,
      where: '$idColumn = ? and $userIdColumn = ?',
      whereArgs: [mealId, userId],
    );
  }
}