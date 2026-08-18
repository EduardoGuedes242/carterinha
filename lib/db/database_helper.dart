import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/carteirinha.dart';

/// Acesso ao banco de dados SQLite local.
///
/// A carteirinha é armazenada como um único registro (id = 1).
class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'carteirinha_multivix.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE carteirinha (
        id             INTEGER PRIMARY KEY,
        matricula      TEXT,
        nome           TEXT,
        curso          TEXT,
        foto           BLOB,
        data_validade  TEXT,
        data_expedicao TEXT,
        identidade     TEXT,
        cpf            TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE carteirinha ADD COLUMN identidade TEXT');
      await db.execute('ALTER TABLE carteirinha ADD COLUMN cpf TEXT');
    }
  }

  /// Retorna a carteirinha salva, ou null se ainda não foi configurada.
  Future<Carteirinha?> getCarteirinha() async {
    final db = await database;
    final rows = await db.query(
      'carteirinha',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Carteirinha.fromMap(rows.first);
  }

  /// Insere ou atualiza a carteirinha (sempre no registro id = 1).
  Future<void> saveCarteirinha(Carteirinha carteirinha) async {
    final db = await database;
    final data = carteirinha.toMap();
    data['id'] = 1;
    await db.insert(
      'carteirinha',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
