import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'form_data.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE patients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT
        age INTEGER
        gender TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE form_data (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_id INTEGER
        medicines TEXT,
        date_time TEXT,
        FOREIGN KEY (patient_id) REFERENCES patients(id)
      )
    ''');
  }

  Future<void> insertPatient(Map<String, dynamic> patient) async {
    Database db = await database;
    await db.insert('patients', patient);
  }

  Future<void> insertFormData(Map<String, dynamic> formData) async {
    Database db = await database;

    await db.insert(
      'form_data',
      {
        'json_data': jsonEncode(formData),
        'date_time': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getAllFormData() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('form_data');

    return List.generate(maps.length, (i) {
      return {
        'id': maps[i]['id'],
        'json_data': jsonDecode(maps[i]['json_data']),
        'date_time': maps[i]['date_time'],
      };
    });
  }

  Future<void> clearAllData() async {
    Database db = await database;
    await db.delete('form_data');
  }
}
