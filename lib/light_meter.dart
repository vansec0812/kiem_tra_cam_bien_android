import 'dart:async';
import 'package:flutter/material.dart';
import 'package:light_sensor/light_sensor.dart';

void main() {
  runApp(const LightSensorApp());
}

class LightSensorApp extends StatelessWidget {
  const LightSensorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const LightMeter(),
    );
  }
}

class LightMeter extends StatefulWidget {
  const LightMeter({super.key});

  @override
  State<LightMeter> createState() => _LightMeterState();
}

class _LightMeterState extends State<LightMeter> {
  int _luxValue = 0;
  StreamSubscription? _subscription;
  bool _hasSensor = true;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() async {
    try {
      // Kiểm tra xem thiết bị có cảm biến ánh sáng không
      final hasSensor = await LightSensor.hasSensor();
      if (hasSensor) {
        _subscription = LightSensor.luxStream().listen((lux) {
          setState(() => _luxValue = lux);
        });
      } else {
        setState(() => _hasSensor = false);
      }
    } catch (e) {
      debugPrint("Lỗi cảm biến: $e");
    }
  }

  @override
  void dispose() {
    _subscription?.cancel(); // Hủy lắng nghe để tiết kiệm pin
    super.dispose();
  }

  // Phân loại mức độ ánh sáng dựa trên chỉ số LUX
  String getLightStatus(int lux) {
    if (lux < 10) return "TỐI OM (Phòng kín)";
    if (lux < 500) return "SÁNG VỪA (Trong nhà)";
    return "RẤT SÁNG (Ngoài trời)";
  }

  @override
  Widget build(BuildContext context) {
    // Tự động thay đổi giao diện theo ánh sáng môi trường (Ngưỡng 50 LUX)
    final bool isDark = _luxValue < 50;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: const Text("Light Meter"),
        backgroundColor: isDark ? Colors.black : Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: _hasSensor
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                Icons.lightbulb,
                size: 120,
                color: isDark ? Colors.amber.withOpacity(0.3) : Colors.orangeAccent
            ),
            const SizedBox(height: 30),
            Text(
              "$_luxValue LUX",
              style: TextStyle(
                  fontSize: 70,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black),
            ),
            const SizedBox(height: 10),
            Text(
              getLightStatus(_luxValue),
              style: TextStyle(
                  fontSize: 20,
                  letterSpacing: 1.2,
                  color: isDark ? Colors.white70 : Colors.black54),
            ),
          ],
        )
            : const Text("Thiết bị này không hỗ trợ cảm biến ánh sáng!"),
      ),
    );
  }
}