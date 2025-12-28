import 'package:flutter/material.dart';
// Import file motion_tracker.dart mà bạn đã viết
import 'motion_tracker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jump Counter',
      debugShowCheckedModeBanner: false, // Tắt biểu tượng debug ở góc màn hình
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.indigo,
      ),
      // Gọi MotionTracker làm màn hình chính
      home: const MotionTracker(),
    );
  }
}