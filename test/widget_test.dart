import 'package:demo_app/app_screens/home/assignment_1/data/attendance_database.dart';
import 'package:demo_app/app_screens/home/assignment_2/data/attendance_api.dart';
import 'package:demo_app/app_screens/home/attendance/screens/attendance_login_screen.dart';
import 'package:demo_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final number in [1, 2]) {
    testWidgets('Assignment $number opens from Home and validates login', (
      tester,
    ) async {
      await tester.pumpWidget(const MyApp());

      final assignment = find.text('Assignment $number');
      await tester.ensureVisible(assignment);
      await tester.tap(assignment);
      await tester.pumpAndSettle();

      final login = tester.widget<AttendanceLoginScreen>(
        find.byType(AttendanceLoginScreen),
      );
      expect(
        login.store,
        number == 1 ? isA<AttendanceDatabase>() : isA<AttendanceApi>(),
      );
      expect(find.text('Attendance Management'), findsOneWidget);
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(find.text('Enter username'), findsOneWidget);
      expect(find.text('Enter password'), findsOneWidget);
    });
  }
}
