import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class MotionTracker extends StatefulWidget {
  const MotionTracker({super.key});

  @override
  State<MotionTracker> createState() => _MotionTrackerState();
}

class _MotionTrackerState extends State<MotionTracker> {
  int _count = 0;
  double _currentAccel = 0.0;
  Color _bgColor = Colors.indigo;

  // Cấu hình ngưỡng (Threshold)
  // Nhảy thường cần lực mạnh hơn lắc tay
  static const double _threshold = 18.0;
  static const int _debounceTime = 700; // ms (Thời gian chờ giữa 2 lần nhảy)
  DateTime _lastTime = DateTime.now();

  StreamSubscription<UserAccelerometerEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    // Lắng nghe dữ liệu từ cảm biến
    _subscription = userAccelerometerEventStream().listen((event) {
      _processMotion(event);
    });
  }

  void _processMotion(UserAccelerometerEvent event) {
    // Tính toán độ lớn vector gia tốc 3 chiều
    // Sử dụng định lý Pythagoras trong không gian 3D
    double accel = sqrt(pow(event.x, 2) + pow(event.y, 2) + pow(event.z, 2));

    // Cập nhật giá trị hiển thị (không dùng setState ở đây để tránh lag UI)
    _currentAccel = accel;

    if (accel > _threshold) {
      final now = DateTime.now();
      if (now.difference(_lastTime).inMilliseconds > _debounceTime) {
        _lastTime = now;
        // Chỉ setState khi thực sự phát hiện một cú nhảy
        setState(() {
          _count++;
          _bgColor = Colors.primaries[Random().nextInt(Colors.primaries.length)];
        });
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel(); // Hủy lắng nghe để tiết kiệm pin
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Container(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_run, size: 100, color: Colors.white),
            const Text("SỐ LẦN NHẢY", style: TextStyle(color: Colors.white70, fontSize: 20)),
            Text(
              "$_count",
              style: const TextStyle(fontSize: 120, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              "Lực hiện tại: ${_currentAccel.toStringAsFixed(2)} m/s²",
              style: const TextStyle(color: Colors.white60),
            ),
          ],
        ),
      ),
    );
  }
}