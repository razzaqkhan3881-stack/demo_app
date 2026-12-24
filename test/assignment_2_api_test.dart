import 'dart:convert';

import 'package:demo_app/app_screens/home/assignment_2/data/attendance_api.dart';
import 'package:demo_app/app_screens/home/attendance/data/attendance_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'Assignment API preserves class IDs and date-specific attendance',
    () async {
      final requests = <http.Request>[];
      final date = DateTime(2026, 12, 2);
      final api = AttendanceApi(
        baseUrl: Uri.parse('http://example.test/api/assignment/'),
        client: MockClient((request) async {
          requests.add(request);
          switch (request.url.path) {
            case '/api/assignment/schedules':
              expect(request.url.queryParameters['weekday'], '3');
              return http.Response(
                jsonEncode([
                  {
                    'id': 5,
                    'weekday': 3,
                    'timeSlot': 0,
                    'group': {
                      'id': 9,
                      'course': {
                        'id': 7,
                        'title': 'New Course',
                        'code': 'NC101',
                      },
                      'discipline': 'CS',
                      'semester': 2,
                      'section': 'B',
                    },
                  },
                ]),
                200,
              );
            case '/api/assignment/classes/9/students':
              expect(request.url.queryParameters['date'], '2026-12-02');
              return http.Response(
                jsonEncode([
                  {
                    'id': 4,
                    'name': 'Student',
                    'registrationNumber': 'REG1',
                    'isPresent': null,
                  },
                ]),
                200,
              );
            case '/api/assignment/students/4/attendance/2026-12-02':
              expect(request.method, 'PUT');
              expect(jsonDecode(request.body), {'isPresent': false});
              return http.Response('', 204);
            case '/api/assignment/courses':
              expect(request.method, 'POST');
              return http.Response(
                '{"message":"This course code already exists."}',
                409,
              );
            default:
              fail('Unexpected request to ${request.url}');
          }
        }),
      );

      final schedule = (await api.schedules(weekday: date.weekday)).single;
      expect(schedule.group.course.id, 7);
      expect(schedule.group.id, 9);

      final student = (await api.students(schedule.group.id, date)).single;
      expect(student.isPresent, isNull);
      await api.markAttendance(student.id, date, false);

      await expectLater(
        api.addCourse(title: 'Duplicate', code: 'NC101'),
        throwsA(isA<AttendanceConflict>()),
      );
      expect(requests, hasLength(4));
    },
  );
}
