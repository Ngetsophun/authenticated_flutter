import 'package:flutter/material.dart';

import 'feature_gyroscope/feature_gyroscope_screen.dart';
import 'finger_print_and_face_auth/finger_and_face_auth_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(

      ),
      home:  HomeScreen(),
    );
  }
}
