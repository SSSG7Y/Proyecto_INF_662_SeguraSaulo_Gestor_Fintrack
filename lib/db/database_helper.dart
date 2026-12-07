import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fintrack.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT,
        color TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY,
        category_id INTEGER,
        category_name TEXT,
        name TEXT,
        description TEXT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        time TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE transactions ADD COLUMN name TEXT');
      await db.execute('ALTER TABLE transactions ADD COLUMN description TEXT');
      await db.execute('ALTER TABLE transactions ADD COLUMN time TEXT');
    }
  }

  Future<void> cacheCategories(List<CategoryModel> categories) async {
    final db = await instance.database;
    final batch = db.batch();
    batch.delete('categories');
    for (final cat in categories) {
      batch.insert(
        'categories',
        cat.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<CategoryModel>> getCachedCategories() async {
    final db = await instance.database;
    final rows = await db.query('categories', orderBy: 'name ASC');
    return rows.map((row) => CategoryModel.fromMap(row)).toList();
  }

  Future<void> cacheTransactions(List<TransactionModel> transactions) async {
    final db = await instance.database;
    final batch = db.batch();
    batch.delete('transactions');
    for (final tx in transactions) {
      batch.insert(
        'transactions',
        tx.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<TransactionModel>> getCachedTransactions() async {
    final db = await instance.database;
    final rows = await db.query('transactions', orderBy: 'date DESC, id DESC');
    return rows.map((row) => TransactionModel.fromMap(row)).toList();
  }

  Future<void> clearAll() async {
    final db = await instance.database;
    await db.delete('transactions');
    await db.delete('categories');
  }
}