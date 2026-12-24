import 'package:flutter/material.dart';

import '../attendance/screens/attendance_login_screen.dart';
import 'data/attendance_database.dart';

class Assignment1Screen extends StatelessWidget {
  const Assignment1Screen({super.key});

  @override
  Widget build(BuildContext context) =>
      AttendanceLoginScreen(store: AttendanceDatabase.instance);
}
