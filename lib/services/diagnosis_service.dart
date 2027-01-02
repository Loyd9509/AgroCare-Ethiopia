import 'dart:math';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'disease_classifier.dart';

class DiagnosisService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();

    _database = await openDatabase(
      join(dbPath, 'agrocare.db'),
      version: 4,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE diagnoses (
            id TEXT PRIMARY KEY,
            user_id TEXT,
            crop_name TEXT NOT NULL,
            disease_name TEXT NOT NULL,
            predicted_label TEXT NOT NULL,
            confidence REAL NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE users (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            email TEXT NOT NULL COLLATE NOCASE UNIQUE,
            password_hash TEXT NOT NULL,
            password_salt TEXT NOT NULL,
            created_at TEXT NOT NULL, role TEXT NOT NULL DEFAULT 'farmer'
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE users (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              email TEXT NOT NULL COLLATE NOCASE UNIQUE,
              password_hash TEXT NOT NULL,
              password_salt TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');
        }

        if (oldVersion < 3) {
          await db.execute('ALTER TABLE diagnoses ADD COLUMN user_id TEXT');
        }
        if (oldVersion < 4) {
          await db.execute(
            "ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'farmer'",
          );
        }
      },
    );

    return _database!;
  }

  static const Map<String, String> _slugs = {
    'Tomato___Early_blight': 'tomato-early-blight',
    'Tomato___Late_blight': 'tomato-late-blight',
    'Tomato___healthy': 'tomato-healthy',
    'Corn_(maize)___Common_rust_': 'maize-common-rust',
    'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot':
        'maize-gray-leaf-spot',
    'Corn_(maize)___healthy': 'maize-healthy',
    'Potato___Early_blight': 'potato-early-blight',
    'Potato___Late_blight': 'potato-late-blight',
    'Potato___healthy': 'potato-healthy',
  };

  Future<bool> get isLoggedIn async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('currentUserId');
  }

  bool canSave(Diagnosis diagnosis) =>
      !diagnosis.isCropMismatch &&
      diagnosis.isConfident &&
      _slugs.containsKey(diagnosis.label);

  static String newId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));

    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  String _cropName(String label) {
    if (label.startsWith('Tomato')) return 'Tomato';
    if (label.startsWith('Corn')) return 'Maize';
    if (label.startsWith('Potato')) return 'Potato';
    return 'Unknown';
  }

  String _diseaseName(String label) {
    return label.split('___').last.replaceAll('_', ' ').trim();
  }

  Future<void> save({required String id, required Diagnosis diagnosis}) async {
    if (!canSave(diagnosis)) {
      throw StateError('This result cannot be saved.');
    }

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('currentUserId');

    if (userId == null) {
      throw StateError('Please log in to save your results.');
    }

    final db = await database;

    await db.insert('diagnoses', {
      'id': id,
      'user_id': userId,
      'crop_name': _cropName(diagnosis.label),
      'disease_name': _diseaseName(diagnosis.label),
      'predicted_label': diagnosis.label,
      'confidence': diagnosis.confidence.clamp(0.0, 1.0),
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('currentUserId');

    if (userId == null) return [];

    final db = await database;

    return db.query(
      'diagnoses',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }
}
