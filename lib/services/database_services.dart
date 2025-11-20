import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseServices {
  static Database? _db;
  static final DatabaseServices instance = DatabaseServices._constructor();

  // Clinic table
  final String clinicTable = 'clinics';
  final String clinicId = 'id';
  final String clinicName = 'name';
  final String clinicCountry = 'country';
  final String clinicSpecialty = 'specialty';

  // Staff/Patient tables
  final String patientTable = 'patients';
  final String doctorTable = 'doctors';
  final String assistantTable = 'assistants';
  final String otherTable = 'others';

  final String personId = 'id';
  final String clinicForeignKey = 'clinic_id';

  // Add these fields
  final String appointmentTable = 'appointments';
  final String appointmentId = 'id';
  final String appointmentClinicForeignKey = 'clinic_id';
  final String appointmentPatientForeignKey = 'patient_id';
  final String appointmentDoctorForeignKey = 'doctor_id';
  final String appointmentPurpose = 'purpose';
  final String appointmentDatetime = 'datetime';
  final String appointmentStatus = 'status';
  final String appointmentCreatedAt = 'created_at';

  // Add these near other table/column definitions
  final String visitTable = 'visits';
  final String visitId = 'id';
  final String visitAppointmentForeignKey = 'appointment_id';
  final String visitNote = 'note';
  final String visitTotalCharges = 'total_charges'; // in cents or as double
  final String visitMedicines =
      'medicines'; // JSON string: ["Paracetamol", "Amoxil"]
  final String visitCreatedAt = 'created_at';

  DatabaseServices._constructor();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await getDatabase();
    return _db!;
  }

  Future<Database> getDatabase() async {
    final databasesDirPath = await getDatabasesPath();
    final databasePath = join(databasesDirPath, 'healix.db');

    return openDatabase(
      databasePath,
      version: 7, // 👈 was 6, now 7
      onCreate: (db, version) async {
        await _createAllTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createStaffAndPatientTables(db);
        if (oldVersion < 3) await _upgradeToV3(db);
        if (oldVersion < 4) await _upgradeToV4(db);
        if (oldVersion < 5) await _upgradeToV5(db);
        if (oldVersion < 6) await _upgradeToV6(db);
        if (oldVersion < 7) await _upgradeToV7(db); // 👈 NEW
      },
    );
  }

  Future<void> _upgradeToV7(Database db) async {
    await db.execute('''
    CREATE TABLE visits (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      appointment_id INTEGER NOT NULL UNIQUE,
      note TEXT,
      total_charges REAL DEFAULT 0.0,
      medicines TEXT, -- JSON string array
      created_at TEXT DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE
    )
  ''');
  }

  Future<void> _upgradeToV6(Database db) async {
    await db.execute('''
    CREATE TABLE appointments (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      clinic_id INTEGER NOT NULL,
      patient_id INTEGER NOT NULL,
      doctor_id INTEGER,
      purpose TEXT,
      datetime TEXT NOT NULL,
      status TEXT DEFAULT 'scheduled' CHECK(status IN ('scheduled', 'completed', 'cancelled')),
      created_at TEXT DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE,
      FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
      FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE SET NULL
    )
  ''');
  }

  // ===== NEW: Upgrade to v5 — Simplify patients table =====
  Future<void> _upgradeToV5(Database db) async {
    // 1. Rename old table
    await db.execute('ALTER TABLE patients RENAME TO patients_old');

    // 2. Create new table WITHOUT visits, account, prescription
    await db.execute('''
    CREATE TABLE patients (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      clinic_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      age INTEGER NOT NULL,
      gender TEXT NOT NULL CHECK(gender IN ('Male', 'Female')),
      contact_info TEXT NOT NULL,
      note TEXT,
      FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE
    )
  ''');

    // 3. Copy only the needed data
    await db.execute('''
    INSERT INTO patients (id, clinic_id, name, age, gender, contact_info, note)
    SELECT id, clinic_id, name, age, gender, contact_info, note FROM patients_old
  ''');

    // 4. Drop old table
    await db.execute('DROP TABLE patients_old');
  }

  // Add this method
  Future<void> _upgradeToV4(Database db) async {
    // Add note column to patients table
    await db.execute('ALTER TABLE patients ADD COLUMN note TEXT');
  }

  // Add this new method
  Future<void> _upgradeToV3(Database db) async {
    // 1. Rename old table
    await db.execute('ALTER TABLE doctors RENAME TO doctors_old');

    // 2. Create new table WITHOUT is_lead
    await db.execute('''
    CREATE TABLE doctors (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      clinic_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      age INTEGER NOT NULL,
      gender TEXT NOT NULL CHECK(gender IN ('Male', 'Female')),
      qualifications TEXT NOT NULL,
      email TEXT,
      phone TEXT,
      FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE
    )
  ''');

    // 3. Copy data (excluding is_lead)
    await db.execute('''
    INSERT INTO doctors (id, clinic_id, name, age, gender, qualifications, email, phone)
    SELECT id, clinic_id, name, age, gender, qualifications, email, phone FROM doctors_old
  ''');

    // 4. Drop old table
    await db.execute('DROP TABLE doctors_old');
  }

  // For fresh installs (v1 → full schema)
  Future<void> _createAllTables(Database db) async {
    await db.execute('''
    CREATE TABLE clinics (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      country TEXT NOT NULL,
      specialty TEXT NOT NULL
    )
  ''');
    await _createStaffAndPatientTables(db);
  }

  // Only the NEW tables (v1 → v2 migration)
  // Only the NEW tables (v1 → v2 migration) — but use FINAL schema
  Future<void> _createStaffAndPatientTables(Database db) async {
    // Patients table (final v5+ schema)
    await db.execute('''
    CREATE TABLE patients (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      clinic_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      age INTEGER NOT NULL,
      gender TEXT NOT NULL CHECK(gender IN ('Male', 'Female')),
      contact_info TEXT NOT NULL,
      note TEXT,
      FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE
    )
  ''');

    // Doctors table (final v3+ schema — WITHOUT is_lead)
    await db.execute('''
    CREATE TABLE doctors (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      clinic_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      age INTEGER NOT NULL,
      gender TEXT NOT NULL CHECK(gender IN ('Male', 'Female')),
      qualifications TEXT NOT NULL,
      email TEXT,
      phone TEXT,
      FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE
    )
  ''');

    // Assistants (unchanged)
    await db.execute('''
    CREATE TABLE assistants (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      clinic_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      age INTEGER NOT NULL,
      gender TEXT NOT NULL CHECK(gender IN ('Male', 'Female')),
      qualifications TEXT NOT NULL,
      email TEXT,
      phone TEXT,
      FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE
    )
  ''');

    // Others (unchanged)
    await db.execute('''
    CREATE TABLE others (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      clinic_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      age INTEGER NOT NULL,
      gender TEXT NOT NULL CHECK(gender IN ('Male', 'Female')),
      roles TEXT NOT NULL,
      email TEXT,
      phone TEXT,
      FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE
    )
  ''');

    // Appointments table (final v6 schema)
    await db.execute('''
    CREATE TABLE appointments (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      clinic_id INTEGER NOT NULL,
      patient_id INTEGER NOT NULL,
      doctor_id INTEGER,
      purpose TEXT,
      datetime TEXT NOT NULL,
      status TEXT DEFAULT 'scheduled' CHECK(status IN ('scheduled', 'completed', 'cancelled')),
      created_at TEXT DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE,
      FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
      FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE SET NULL
    )
  ''');

    await db.execute('''
  CREATE TABLE visits (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    appointment_id INTEGER NOT NULL UNIQUE,
    note TEXT,
    total_charges REAL DEFAULT 0.0,
    medicines TEXT,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE
  )
''');
  }

  // =============== Clinic Methods ===============
  Future<int> addClinic(Map<String, dynamic> clinic) async {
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

  Future<List<Map<String, dynamic>>> getAllClinics() async {
    final db = await database;
    return await db.query(clinicTable);
  }

  // =============== Count Methods ===============
  Future<int> getPatientCount(int clinicId) async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM $patientTable WHERE $clinicForeignKey = ?',
        [clinicId],
      ),
    );
    return count ?? 0;
  }

  Future<int> getDoctorCount(int clinicId) async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM $doctorTable WHERE $clinicForeignKey = ?',
        [clinicId],
      ),
    );
    return count ?? 0;
  }

  Future<int> getAssistantCount(int clinicId) async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM $assistantTable WHERE $clinicForeignKey = ?',
        [clinicId],
      ),
    );
    return count ?? 0;
  }

  Future<int> getOtherCount(int clinicId) async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM $otherTable WHERE $clinicForeignKey = ?',
        [clinicId],
      ),
    );
    return count ?? 0;
  }

  // =============== Data Storage Helpers ===============
  String toJsonString(List<dynamic> list) =>
      '[${list.map((e) => '"$e"').join(',')}]]';
  // Note: For complex objects, use jsonEncode() from dart:convert

  Future<void> resetDatabase() async {
    // Close the current database connection
    if (_db != null) {
      await _db!.close();
      _db = null;
    }

    // Delete the physical database file
    final databasesDirPath = await getDatabasesPath();
    final databasePath = join(databasesDirPath, 'healix.db');
    await deleteDatabase(databasePath);

    // Reopen (this will trigger onCreate with fresh tables)
    _db = await getDatabase();
  }

  // lib/services/database_services.dart

  // 1. Daily appointments by status (last 7 days)
  Future<List<Map<String, dynamic>>> getDailyAppointmentsByStatus(
    int clinicId,
  ) async {
    final db = await database;
    final now = DateTime.now();
    final sevenDaysAgo = DateTime(now.year, now.month, now.day - 6);

    // Generate all dates from 7 days ago to today (to fill gaps)
    final allDates = List.generate(7, (i) {
      final date = DateTime(
        sevenDaysAgo.year,
        sevenDaysAgo.month,
        sevenDaysAgo.day + i,
      );
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    });

    // Query actual data
    final results = await db.rawQuery(
      '''
    SELECT 
      date(datetime) as day,
      status,
      COUNT(*) as count
    FROM appointments
    WHERE clinic_id = ? 
      AND date(datetime) >= ?
    GROUP BY day, status
    ORDER BY day
  ''',
      [clinicId, allDates.first],
    );

    // Reorganize into: { day: { scheduled: X, completed: Y, cancelled: Z } }
    final data = <String, Map<String, int>>{};
    for (final day in allDates) {
      data[day] = {'scheduled': 0, 'completed': 0, 'cancelled': 0};
    }

    for (final row in results) {
      final day = row['day'] as String;
      final status = row['status'] as String;
      final count = row['count'] as int;
      if (data.containsKey(day) &&
          ['scheduled', 'completed', 'cancelled'].contains(status)) {
        data[day]![status] = count;
      }
    }

    return allDates.map((day) => {'day': day, ...data[day]!}).toList();
  }

  // 2. New vs Returning Patients (all-time)
  Future<Map<String, int>> getPatientTypeCounts(int clinicId) async {
    final db = await database;

    // Count patients with exactly 1 appointment = new
    // Count patients with 2+ appointments = returning
    final result = await db.rawQuery(
      '''
    WITH patient_app_counts AS (
      SELECT 
        patient_id,
        COUNT(*) as app_count
      FROM appointments
      WHERE clinic_id = ?
      GROUP BY patient_id
    )
    SELECT
      SUM(CASE WHEN app_count = 1 THEN 1 ELSE 0 END) as new_patients,
      SUM(CASE WHEN app_count > 1 THEN 1 ELSE 0 END) as returning_patients
    FROM patient_app_counts
  ''',
      [clinicId],
    );

    final row = result.first;
    return {
      'new': row['new_patients'] as int? ?? 0,
      'returning': row['returning_patients'] as int? ?? 0,
    };
  }

  // 3. Cumulative Revenue (last 30 days)
  Future<List<Map<String, dynamic>>> getCumulativeRevenue(int clinicId) async {
    final db = await database;
    final now = DateTime.now();
    final thirtyDaysAgo = DateTime(now.year, now.month, now.day - 29);

    final results = await db.rawQuery(
      '''
    SELECT 
      date(a.datetime) as day,
      SUM(v.total_charges) as daily_revenue
    FROM appointments a
    JOIN visits v ON a.id = v.appointment_id
    WHERE 
      a.clinic_id = ? 
      AND a.status = 'completed'
      AND date(a.datetime) >= ?
    GROUP BY day
    ORDER BY day
  ''',
      [
        clinicId,
        '${thirtyDaysAgo.year}-${thirtyDaysAgo.month.toString().padLeft(2, '0')}-${thirtyDaysAgo.day.toString().padLeft(2, '0')}',
      ],
    );

    // Build cumulative sum
    double cumulative = 0.0;
    final data = <Map<String, dynamic>>[];
    DateTime currentDate = thirtyDaysAgo;

    for (int i = 0; i < 30; i++) {
      final dateStr =
          '${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}';
      final daily = results.firstWhere(
        (r) => r['day'] == dateStr,
        orElse: () => {'day': dateStr, 'daily_revenue': 0.0},
      );
      final dailyRevenue = (daily['daily_revenue'] as num?)?.toDouble() ?? 0.0;
      cumulative += dailyRevenue;

      data.add({'day': dateStr, 'cumulative': cumulative});

      currentDate = DateTime(
        currentDate.year,
        currentDate.month,
        currentDate.day + 1,
      );
    }

    return data;
  }

  // Get daily appointment COUNT (not cumulative)
  Future<Map<DateTime, int>> getDailyAppointmentCounts(int clinicId) async {
    final db = await database;
    final now = DateTime.now();
    final thirtyDaysAgo = DateTime(now.year, now.month, now.day - 29);

    final results = await db.rawQuery(
      '''
    SELECT date(datetime) as day, COUNT(*) as count
    FROM appointments
    WHERE clinic_id = ? AND date(datetime) >= ?
    GROUP BY day
  ''',
      [
        clinicId,
        '${thirtyDaysAgo.year}-${thirtyDaysAgo.month.toString().padLeft(2, '0')}-${thirtyDaysAgo.day.toString().padLeft(2, '0')}',
      ],
    );

    // Fill all dates (including zeros)
    final data = <DateTime, int>{};
    for (int i = 0; i < 30; i++) {
      final date = DateTime(
        thirtyDaysAgo.year,
        thirtyDaysAgo.month,
        thirtyDaysAgo.day + i,
      );
      data[date] = 0;
    }

    for (final row in results) {
      final dayStr = row['day'] as String;
      final date = DateTime.parse('$dayStr 00:00:00');
      data[date] = (row['count'] as int);
    }

    return data;
  }

  // Get daily REVENUE (not cumulative)
  Future<Map<DateTime, double>> getDailyRevenueMap(int clinicId) async {
    final db = await database;
    final now = DateTime.now();
    final thirtyDaysAgo = DateTime(now.year, now.month, now.day - 29);

    final results = await db.rawQuery(
      '''
    SELECT date(a.datetime) as day, COALESCE(SUM(v.total_charges), 0) as revenue
    FROM appointments a
    LEFT JOIN visits v ON a.id = v.appointment_id AND a.status = 'completed'
    WHERE a.clinic_id = ? AND date(a.datetime) >= ?
    GROUP BY day
  ''',
      [
        clinicId,
        '${thirtyDaysAgo.year}-${thirtyDaysAgo.month.toString().padLeft(2, '0')}-${thirtyDaysAgo.day.toString().padLeft(2, '0')}',
      ],
    );

    final data = <DateTime, double>{};
    for (int i = 0; i < 30; i++) {
      final date = DateTime(
        thirtyDaysAgo.year,
        thirtyDaysAgo.month,
        thirtyDaysAgo.day + i,
      );
      data[date] = 0.0;
    }

    for (final row in results) {
      final dayStr = row['day'] as String;
      final date = DateTime.parse('$dayStr 00:00:00');
      data[date] = (row['revenue'] as double?) ?? 0.0;
    }

    return data;
  }
}
