import '../models/attendance_models.dart';

/// Persistence used by the attendance screens.
abstract interface class AttendanceStore {
  Future<List<Course>> courses();
  Future<void> addCourse({required String title, required String code});
  Future<List<ClassGroup>> classes();
  Future<void> addClass({
    required int courseId,
    required String discipline,
    required int semester,
    required String section,
  });
  Future<List<ClassSchedule>> schedules({int? weekday});
  Future<void> saveSchedule({
    int? id,
    required int classId,
    required int weekday,
    required int timeSlot,
  });
  Future<void> deleteSchedule(int id);
  Future<List<AttendanceStudent>> students(int classId, DateTime date);
  Future<void> addStudent({
    required int classId,
    required String registrationNumber,
    required String name,
    required DateTime date,
  });
  Future<void> markAttendance(int studentId, DateTime date, bool present);
}

class AttendanceConflict implements Exception {
  const AttendanceConflict();
}

class AttendanceRequestException implements Exception {
  const AttendanceRequestException(this.message);

  final String message;
}

String attendanceDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
