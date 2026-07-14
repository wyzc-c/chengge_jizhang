 import 'package:sqflite/sqflite.dart';
 import 'package:path/path.dart';
 import '../models/expense.dart';
 
 class DatabaseHelper {
   static final DatabaseHelper instance = DatabaseHelper._init();
   static Database? _database;
 
   DatabaseHelper._init();
 
   Future<Database> get database async {
     if (_database != null) return _database!;
     _database = await _initDB('chengge_jizhang.db');
     return _database!;
   }
 
   Future<Database> _initDB(String fileName) async {
     final dbPath = await getDatabasesPath();
     final path = join(dbPath, fileName);
     return await openDatabase(path, version: 1, onCreate: _createDB);
   }
 
   Future<void> _createDB(Database db, int version) async {
     await db.execute('''
       CREATE TABLE expenses (
         id INTEGER PRIMARY KEY AUTOINCREMENT,
         category_level1 TEXT NOT NULL,
         category_level2 TEXT NOT NULL,
         amount REAL NOT NULL,
         date TEXT NOT NULL,
         note TEXT DEFAULT '',
         created_at TEXT NOT NULL
       )
     ''');
 
     await db.execute('''
       CREATE INDEX idx_expenses_date ON expenses(date)
     ''');
   }
 
   Future<int> insert(Expense expense) async {
     final db = await database;
     return await db.insert('expenses', expense.toMap());
   }
 
   Future<List<Expense>> getAll({String? orderBy}) async {
     final db = await database;
     final maps = await db.query(
       'expenses',
       orderBy: orderBy ?? 'date DESC, created_at DESC',
     );
     return maps.map((map) => Expense.fromMap(map)).toList();
   }
 
   Future<List<Expense>> getByDateRange(
       DateTime start, DateTime end) async {
     final db = await database;
     final startStr = start.toIso8601String().substring(0, 10);
     final endStr = end.toIso8601String().substring(0, 10);
     final maps = await db.query(
       'expenses',
       where: 'date >= ? AND date <= ?',
       whereArgs: [startStr, endStr],
       orderBy: 'date DESC, created_at DESC',
     );
     return maps.map((map) => Expense.fromMap(map)).toList();
   }
 
   Future<List<Expense>> getByCategory(
       String categoryLevel1, {String? categoryLevel2}) async {
     final db = await database;
     String? where;
     List<dynamic>? whereArgs;
     if (categoryLevel2 != null) {
       where = 'category_level1 = ? AND category_level2 = ?';
       whereArgs = [categoryLevel1, categoryLevel2];
     } else {
       where = 'category_level1 = ?';
       whereArgs = [categoryLevel1];
     }
     final maps = await db.query(
       'expenses',
       where: where,
       whereArgs: whereArgs,
       orderBy: 'date DESC',
     );
     return maps.map((map) => Expense.fromMap(map)).toList();
   }
 
   Future<double> getTotalByMonth(int year, int month) async {
     final db = await database;
     final monthStr =
         '$year-${month.toString().padLeft(2, '0')}';
     final result = await db.rawQuery('''
       SELECT COALESCE(SUM(amount), 0) as total
       FROM expenses
       WHERE date LIKE '$monthStr%'
     ''');
     return (result.first['total'] as num).toDouble();
   }
 
   Future<Map<String, double>> getTotalByCategoryMonth(
       int year, int month) async {
     final db = await database;
     final monthStr =
         '$year-${month.toString().padLeft(2, '0')}';
     final result = await db.rawQuery('''
       SELECT category_level1, COALESCE(SUM(amount), 0) as total
       FROM expenses
       WHERE date LIKE '$monthStr%'
       GROUP BY category_level1
       ORDER BY total DESC
     ''');
     final map = <String, double>{};
     for (final row in result) {
       map[row['category_level1'] as String] =
           (row['total'] as num).toDouble();
     }
     return map;
   }
 
   Future<List<Map<String, dynamic>>> getDailySumInMonth(
       int year, int month) async {
     final db = await database;
     final monthStr =
         '$year-${month.toString().padLeft(2, '0')}';
     return await db.rawQuery('''
       SELECT date, COALESCE(SUM(amount), 0) as total
       FROM expenses
       WHERE date LIKE '$monthStr%'
       GROUP BY date
       ORDER BY date ASC
     ''');
   }
 
   Future<int> update(Expense expense) async {
     final db = await database;
     return await db.update(
       'expenses',
       expense.toMap(),
       where: 'id = ?',
       whereArgs: [expense.id],
     );
   }
 
   Future<int> delete(int id) async {
     final db = await database;
     return await db.delete(
       'expenses',
       where: 'id = ?',
       whereArgs: [id],
     );
   }
 
   Future<void> deleteAll() async {
     final db = await database;
     await db.delete('expenses');
   }
 
   Future<void> close() async {
     final db = await database;
     db.close();
     _database = null;
   }
 }
