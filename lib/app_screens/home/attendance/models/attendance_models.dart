class Course {
  const Course({required this.id, required this.title, required this.code});

  final int id;
  final String title;
  final String? code;

  String get label => code == null ? title : '$title ($code)';
}

class ClassGroup {
  const ClassGroup({
    required this.id,
    required this.course,
    required this.discipline,
    required this.semester,
    required this.section,
  });

  final int id;
  final Course course;
  final String discipline;
  final int semester;
  final String section;

  String get label => '$discipline • Semester $semester • Section $section';
}

const scheduleDays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

const scheduleTimeSlots = [
  '08:30 AM - 09:30 AM',
  '09:30 AM - 10:30 AM',
  '10:30 AM - 11:30 AM',
  '11:30 AM - 12:30 PM',
  '12:30 PM - 01:30 PM',
  '02:00 PM - 03:00 PM',
  '03:00 PM - 04:00 PM',
  '04:00 PM - 05:00 PM',
];

class ClassSchedule {
  const ClassSchedule({
    required this.id,
    required this.group,
    required this.weekday,
    required this.timeSlot,
  });

  final int id;
  final ClassGroup group;
  final int weekday;
  final int timeSlot;

  String get dayLabel => scheduleDays[weekday - 1];
  String get timeLabel => scheduleTimeSlots[timeSlot];
}

class AttendanceStudent {
  const AttendanceStudent({
    required this.id,
    required this.registrationNumber,
    required this.name,
    required this.isPresent,
  });

  final int id;
  final String registrationNumber;
  final String name;
  final bool? isPresent;
}
