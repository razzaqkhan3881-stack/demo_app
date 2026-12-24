import 'package:flutter/material.dart';

import '../attendance/screens/attendance_login_screen.dart';
import 'data/attendance_api.dart';

class Assignment2Screen extends StatelessWidget {
  const Assignment2Screen({super.key});

  @override
  Widget build(BuildContext context) =>
      AttendanceLoginScreen(store: AttendanceApi.instance);
}
