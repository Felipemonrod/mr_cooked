import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'favorite_helper.dart';
import 'rejected_helper.dart';
import 'user_helper.dart';

class DatabaseHelper {
  // Cria Instancia
  static final DatabaseHelper _instance = DatabaseHelper.internal();
  // Faz com que utilize a mesma instancia ao inves de recriar
  factory DatabaseHelper() => _instance;

  // Usado para construir a instancia
  DatabaseHelper.internal();

  Database? _db;
  // Se não retornar nao abre
  Future<Database?> get db async {
    if (_db != null) {
      return _db;
    }
    _db = await initDb();
    return _db;
  }

  Future<Database?> initDb() async {
    // Espera a resposta do android e pega o Diretorio para o SQLite
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'mr_cooked.db');

    try {
      return await openDatabase(
        path,
        version: 3,
        onCreate: _onCreateDB,
        onUpgrade: _onUpgradeDB,
      );
    } catch (e) {
      debugPrint('Erro ao abrir o banco: $e');
      return null;
    }
  }
  // Executa na primeira vez prara criar o banco
  Future<void> _onCreateDB(Database db, int version) async {
    await db.execute(FavoriteHelper.createScript);
    await db.execute(RejectedHelper.createScript);
    await db.execute(UserHelper.createScript);        
  }

  // Apaga o banco e recriar fazendo um update
  Future<void> _onUpgradeDB(Database db, int oldVersion, int newVersion) async {
    await db.execute('drop table if exists ${FavoriteHelper.tableName}');
    await db.execute('drop table if exists ${RejectedHelper.tableName}');
    await db.execute('drop table if exists ${UserHelper.tableName}');  
    await _onCreateDB(db, newVersion);
  }
}
