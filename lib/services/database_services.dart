import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite/sqlite_api.dart';

class DatabaseServices {
  static Database? _db;
  static final DatabaseServices instance = DatabaseServices._constructor();
  final String clinicTable = 'clinics';
  final String clinicId = 'id';
  final String clinicName = 'name';
  final String clinicCountry = 'country';
  final String clinicSpecialty = 'specialty';

  DatabaseServices._constructor();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await getDatabase();
    return _db!;
  }

  Future<Database> getDatabase() async {
    final databasesDirPath = await getDatabasesPath();
    final databasePath = join(databasesDirPath, 'healix.db');
    final database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $clinicTable (
            $clinicId INTEGER PRIMARY KEY AUTOINCREMENT,
            $clinicName TEXT NOT NULL,
            $clinicCountry TEXT NOT NULL,
            $clinicSpecialty TEXT NOT NULL
          )
        ''');
      },
    );
    return database;
  }

  Future<int> addClinic(Map<String, String> clinic) async {
    final db = await database;
    return await db.insert(clinicTable, clinic);
  }

  Future<bool> clinicExists() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM $clinicTable'),
    );
    return (count ?? 0) > 0;
  }

  Future<Map<String, dynamic>?> getClinic() async {
    final db = await database;
    final List<Map<String, dynamic>> clinics = await db.query(clinicTable);
    // Assuming only one clinic is stored (as per your onboarding flow)
    return clinics.isNotEmpty ? clinics.first : null;
  }

  Future<List<Map<String, dynamic>>> getAllClinics() async {
    final db = await database;
    final List<Map<String, dynamic>> clinics = await db.query(clinicTable);
    return clinics; // Returns empty list if none
  }
}
