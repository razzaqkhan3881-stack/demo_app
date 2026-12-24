import 'package:demo_app/app_screens/home/attendance/data/attendance_store.dart';
import 'package:demo_app/app_screens/home/attendance/models/attendance_models.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    show databaseFactoryFfiWeb;

class AttendanceDatabase implements AttendanceStore {
  AttendanceDatabase({this._factory, this._path = 'attendance.db'});

  static final instance = AttendanceDatabase();

  final DatabaseFactory? _factory;
  final String _path;
  Future<Database>? _opening;
  late bool _hasRegistrationKey;

  Future<Database> get _database =>
      _opening ??= _open().onError<Object>((error, stack) {
        _opening = null;
        Error.throwWithStackTrace(error, stack);
      });

  Future<Database> _open() async {
    final factory =
        _factory ?? (kIsWeb ? databaseFactoryFfiWeb : databaseFactory);
    final db = await factory.openDatabase(
      _path,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createSchema,
      ),
    );
    // Earlier databases used a case-insensitive registration number column.
    final columns = await db.rawQuery('PRAGMA table_info(students)');
    _hasRegistrationKey = columns.any(
      (column) => column['name'] == 'registration_key',
    );
    return db;
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening == null) return;
    await (await opening).close();
    _opening = null;
  }

  Future<void> _createSchema(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE courses (
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        code TEXT UNIQUE COLLATE NOCASE
      )
    ''');
    batch.execute('''
      CREATE TABLE class_groups (
        id INTEGER PRIMARY KEY,
        course_id INTEGER NOT NULL REFERENCES courses(id),
        discipline TEXT NOT NULL,
        semester INTEGER NOT NULL CHECK (semester BETWEEN 1 AND 8),
        section TEXT NOT NULL,
        UNIQUE (course_id, discipline, semester, section)
      )
    ''');
    batch.execute('''
      CREATE TABLE schedules (
        id INTEGER PRIMARY KEY,
        class_id INTEGER NOT NULL REFERENCES class_groups(id),
        weekday INTEGER NOT NULL CHECK (weekday BETWEEN 1 AND 6),
        time_slot INTEGER NOT NULL CHECK (time_slot BETWEEN 0 AND 7),
        UNIQUE (class_id, weekday, time_slot)
      )
    ''');
    batch.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY,
        class_id INTEGER NOT NULL REFERENCES class_groups(id),
        registration_number TEXT NOT NULL,
        registration_key TEXT NOT NULL,
        name TEXT NOT NULL,
        UNIQUE (class_id, registration_key)
      )
    ''');
    batch.execute('''
      CREATE TABLE attendance (
        student_id INTEGER NOT NULL REFERENCES students(id),
        attendance_date TEXT NOT NULL,
        is_present INTEGER NOT NULL CHECK (is_present IN (0, 1)),
        PRIMARY KEY (student_id, attendance_date)
      )
    ''');
    const starterCourses = {
      'Programming Fundamentals': 'CS101',
      'Object Oriented Programming': null,
      'Database Systems': 'CS302',
      'Mobile Application Development': 'CS305',
      'Data Structures': null,
      'Artificial Intelligence': 'CS505',
      'Software Engineering': 'CS501',
    };
    for (final course in starterCourses.entries) {
      batch.insert('courses', {'title': course.key, 'code': course.value});
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<List<Course>> courses() async {
    final db = await _database;
    final rows = await db.query('courses', orderBy: 'title COLLATE NOCASE, id');
    return rows.map<Course>(_courseFromRow).toList();
  }

  @override
  Future<void> addCourse({required String title, required String code}) async {
    final db = await _database;
    await _saveUnique(
      () => db.insert('courses', {'title': title, 'code': code}),
    );
  }

  static const _classColumns = '''
    g.id AS class_id, g.discipline, g.semester, g.section,
    c.id, c.title, c.code
  ''';

  @override
  Future<List<ClassGroup>> classes() async {
    final db = await _database;
    final rows = await db.rawQuery('''
      SELECT $_classColumns
      FROM class_groups g JOIN courses c ON c.id = g.course_id
      ORDER BY c.title COLLATE NOCASE, g.discipline, g.semester, g.section
    ''');
    return rows.map<ClassGroup>(_classFromRow).toList();
  }

  @override
  Future<void> addClass({
    required int courseId,
    required String discipline,
    required int semester,
    required String section,
  }) async {
    final db = await _database;
    await _saveUnique(
      () => db.insert('class_groups', {
        'course_id': courseId,
        'discipline': discipline,
        'semester': semester,
        'section': section,
      }),
    );
  }

  @override
  Future<List<ClassSchedule>> schedules({int? weekday}) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT s.id AS schedule_id, s.weekday, s.time_slot, $_classColumns
      FROM schedules s
      JOIN class_groups g ON g.id = s.class_id
      JOIN courses c ON c.id = g.course_id
      ${weekday == null ? '' : 'WHERE s.weekday = ?'}
      ORDER BY s.weekday, s.time_slot, c.title COLLATE NOCASE, s.id
    ''',
      [?weekday],
    );
    return rows.map<ClassSchedule>(_scheduleFromRow).toList();
  }

  @override
  Future<void> saveSchedule({
    int? id,
    required int classId,
    required int weekday,
    required int timeSlot,
  }) async {
    final db = await _database;
    final values = {
      'class_id': classId,
      'weekday': weekday,
      'time_slot': timeSlot,
    };
    await _saveUnique(
      () => id == null
          ? db.insert('schedules', values)
          : db.update('schedules', values, where: 'id = ?', whereArgs: [id]),
    );
  }

  @override
  Future<void> deleteSchedule(int id) async {
    final db = await _database;
    await db.delete('schedules', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<AttendanceStudent>> students(int classId, DateTime date) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT s.id, s.registration_number, s.name, a.is_present
      FROM students s
      LEFT JOIN attendance a
        ON a.student_id = s.id AND a.attendance_date = ?
      WHERE s.class_id = ?
      ORDER BY s.name COLLATE NOCASE, s.id
    ''',
      [attendanceDateKey(date), classId],
    );
    return rows.map<AttendanceStudent>(_studentFromRow).toList();
  }

  @override
  Future<void> addStudent({
    required int classId,
    required String registrationNumber,
    required String name,
    required DateTime date,
  }) async {
    final db = await _database;
    await _saveUnique(
      () => db.transaction((txn) async {
        final studentId = await txn.insert('students', {
          'class_id': classId,
          'registration_number': registrationNumber,
          if (_hasRegistrationKey)
            'registration_key': registrationNumber.toLowerCase(),
          'name': name,
        });
        await _writeAttendance(txn, studentId, date, true);
      }),
    );
  }

  @override
  Future<void> markAttendance(
    int studentId,
    DateTime date,
    bool present,
  ) async {
    final db = await _database;
    await _writeAttendance(db, studentId, date, present);
  }

  Future<void> _writeAttendance(
    DatabaseExecutor db,
    int studentId,
    DateTime date,
    bool present,
  ) async {
    await db.insert('attendance', {
      'student_id': studentId,
      'attendance_date': attendanceDateKey(date),
      'is_present': present ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> _saveUnique(Future<void> Function() save) async {
    try {
      await save();
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) throw const AttendanceConflict();
      rethrow;
    }
  }
}

Course _courseFromRow(Map<String, Object?> row) => Course(
  id: row['id'] as int,
  title: row['title'] as String,
  code: row['code'] as String?,
);

ClassGroup _classFromRow(Map<String, Object?> row) => ClassGroup(
  id: row['class_id'] as int,
  course: _courseFromRow(row),
  discipline: row['discipline'] as String,
  semester: row['semester'] as int,
  section: row['section'] as String,
);

ClassSchedule _scheduleFromRow(Map<String, Object?> row) => ClassSchedule(
  id: row['schedule_id'] as int,
  group: _classFromRow(row),
  weekday: row['weekday'] as int,
  timeSlot: row['time_slot'] as int,
);

AttendanceStudent _studentFromRow(Map<String, Object?> row) =>
    AttendanceStudent(
      id: row['id'] as int,
      registrationNumber: row['registration_number'] as String,
      name: row['name'] as String,
      isPresent: switch (row['is_present']) {
        1 => true,
        0 => false,
        _ => null,
      },
    );
