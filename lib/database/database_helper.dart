import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/pessoa.dart';

class DatabaseHelper {
  // Singleton - uma instância apenas
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  // Getter do banco
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Inicialização do banco
  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'pessoas.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Criação da tabela e inserção inicial
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pessoas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        idade INTEGER NOT NULL
      )
    ''');

    await _inserirDadosIniciais(db);
  }

  Future<void> _inserirDadosIniciais(Database db) async {
    await db.insert('pessoas', {'nome': 'João Silva', 'idade': 25});
    await db.insert('pessoas', {'nome': 'Maria Santos', 'idade': 30});
    await db.insert('pessoas', {'nome': 'Pedro Oliveira', 'idade': 22});
  }

  // INSERIR
  Future<int> inserirPessoa(Pessoa pessoa) async {
    final db = await database;
    return await db.insert('pessoas', pessoa.toMap());
  }

  // LISTAR
  Future<List<Pessoa>> listarPessoas() async {
    final db = await database;
    final maps = await db.query('pessoas', orderBy: 'nome ASC');
    return List.generate(maps.length, (i) => Pessoa.fromMap(maps[i]));
  }

  // DELETAR
  Future<int> deletarPessoa(int id) async {
    final db = await database;
    return await db.delete('pessoas', where: 'id = ?', whereArgs: [id]);
  }

  // CONTAR
  Future<int> contarPessoas() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM pessoas');
    return result.first['count'] as int;
  }
}
