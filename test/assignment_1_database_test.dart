import 'dart:io';

import 'package:demo_app/app_screens/home/assignment_1/data/attendance_database.dart';
import 'package:demo_app/app_screens/home/attendance/data/attendance_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  for (final legacyRoster in [false, true]) {
    test(
      legacyRoster
          ? 'saves attendance with the older student table'
          : 'saves schedules and keeps attendance separate by class and date',
      () async {
        sqfliteFfiInit();
        final directory = await Directory.systemTemp.createTemp(
          'assignment_1_',
        );
        final databasePath = path.join(directory.path, 'attendance.db');
        AttendanceDatabase openDatabase() => AttendanceDatabase(
          factory: databaseFactoryFfiNoIsolate,
          path: databasePath,
        );

        var db = openDatabase();
        addTearDown(() async {
          await db.close();
          final file = File(databasePath);
          if (await file.exists()) await file.delete();
          await directory.delete();
        });

        if (legacyRoster) {
          await db.courses();
          await db.close();
          await _useLegacyStudentTable(databasePath);
        }

        await db.addCourse(title: 'Flutter Development', code: 'FL101');
        final course = (await db.courses()).singleWhere(
          (course) => course.code == 'FL101',
        );
        for (final section in ['A', 'B']) {
          await db.addClass(
            courseId: course.id,
            discipline: 'CS',
            semester: 3,
            section: section,
          );
        }
        final [classA, classB] = await db.classes();

        await db.saveSchedule(
          classId: classA.id,
          weekday: DateTime.monday,
          timeSlot: 0,
        );
        final schedule = (await db.schedules()).single;
        await db.saveSchedule(
          id: schedule.id,
          classId: classA.id,
          weekday: DateTime.tuesday,
          timeSlot: 2,
        );
        expect(await db.schedules(weekday: DateTime.monday), isEmpty);

        final firstDate = DateTime(2026, 12, 21);
        final secondDate = DateTime(2026, 12, 22);
        await db.addStudent(
          classId: classA.id,
          registrationNumber: 'REG-01',
          name: 'Student A',
          date: firstDate,
        );
        await expectLater(
          db.addStudent(
            classId: classA.id,
            registrationNumber: 'reg-01',
            name: 'Duplicate',
            date: firstDate,
          ),
          throwsA(isA<AttendanceConflict>()),
        );
        await db.addStudent(
          classId: classB.id,
          registrationNumber: 'REG-01',
          name: 'Student B',
          date: secondDate,
        );
        final studentA = (await db.students(classA.id, firstDate)).single;
        await db.markAttendance(studentA.id, firstDate, false);

        await db.close();
        db = openDatabase();

        final updated = (await db.schedules(weekday: DateTime.tuesday)).single;
        expect(updated.id, schedule.id);
        expect(updated.group.id, classA.id);
        expect(updated.timeSlot, 2);
        expect(
          (await db.students(classA.id, firstDate)).single.isPresent,
          isFalse,
        );
        expect(
          (await db.students(classA.id, secondDate)).single.isPresent,
          isNull,
        );
        expect(
          (await db.students(classB.id, firstDate)).single.isPresent,
          isNull,
        );
        expect(
          (await db.students(classB.id, secondDate)).single.isPresent,
          isTrue,
        );

        await db.deleteSchedule(schedule.id);
        expect(await db.schedules(), isEmpty);
        expect(await db.classes(), hasLength(2));
      },
    );
  }
}

Future<void> _useLegacyStudentTable(String databasePath) async {
  final db = await databaseFactoryFfiNoIsolate.openDatabase(databasePath);
  try {
    await db.transaction((txn) async {
      await txn.execute('DROP TABLE students');
      await txn.execute('''
        CREATE TABLE students (
          id INTEGER PRIMARY KEY,
          class_id INTEGER NOT NULL REFERENCES class_groups(id),
          registration_number TEXT NOT NULL COLLATE NOCASE,
          name TEXT NOT NULL,
          UNIQUE (class_id, registration_number)
        )
      ''');
    });
  } finally {
    await db.close();
  }
}
