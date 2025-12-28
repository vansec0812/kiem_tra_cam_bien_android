import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const GPSApp());
}

class GPSApp extends StatelessWidget {
  const GPSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      home: const GPSHome(),
    );
  }
}

class GPSHome extends StatefulWidget {
  const GPSHome({super.key});

  @override
  State<GPSHome> createState() => _GPSHomeState();
}

class _GPSHomeState extends State<GPSHome> {
  // --- Biến cho GPS (Geolocator) ---
  String _locationMessage = "Đang lấy vị trí...";

  // --- Biến cho La bàn (Magnetometer) ---
  double _heading = 0.0;
  StreamSubscription? _magSub;

  @override
  void initState() {
    super.initState();
    _initCompass(); // Khởi tạo la bàn
    _determinePosition(); // Lấy vị trí GPS lần đầu
  }

  // Lắng nghe từ trường để tính toán hướng (La bàn)
  void _initCompass() {
    _magSub = magnetometerEventStream().listen((event) {
      setState(() {
        // Tính góc hướng Bắc dựa trên tọa độ X và Y của từ trường
        _heading = atan2(event.y, event.x);
      });
    });
  }

  // Hàm xử lý quyền và lấy tọa độ GPS
  Future<void> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _locationMessage = "Hãy bật GPS trên thiết bị!");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _locationMessage = "Quyền GPS bị từ chối.");
        return;
      }
    }

    // Lấy vị trí với độ chính xác cao
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
    );

    setState(() {
      _locationMessage = "Vĩ độ: ${position.latitude.toStringAsFixed(4)}\n"
          "Kinh độ: ${position.longitude.toStringAsFixed(4)}\n"
          "Độ cao: ${position.altitude.toStringAsFixed(1)}m";
    });
  }

  @override
  void dispose() {
    _magSub?.cancel(); // Hủy lắng nghe cảm biến khi thoát ứng dụng
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Chuyển đổi Radian sang Độ (0 - 360)
    double headingDegrees = _heading * 180 / pi;
    if (headingDegrees < 0) headingDegrees += 360;

    return Scaffold(
      appBar: AppBar(
        title: const Text("EXPLORER TOOL (GPS & COMPASS)"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // KHỐI VỊ TRÍ GPS
            _buildCard("VỊ TRÍ HIỆN TẠI", Icons.my_location, Colors.greenAccent,
                Text(
                    _locationMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 17, height: 1.5)
                )
            ),

            const SizedBox(height: 20),

            // KHỐI LA BÀN
            _buildCard("LA BÀN", Icons.explore, Colors.redAccent,
                Column(
                  children: [
                    Text(
                        "${headingDegrees.toStringAsFixed(0)}°",
                        style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold)
                    ),
                    const Text("HƯỚNG BẮC", style: TextStyle(color: Colors.white54)),
                    const SizedBox(height: 20),
                    // Xoay icon kim chỉ nam theo hướng cảm biến
                    Transform.rotate(
                      angle: -_heading,
                      child: const Icon(Icons.navigation, size: 120, color: Colors.redAccent),
                    ),
                  ],
                )
            ),
          ],
        ),
      ),
      // Nút làm mới tọa độ
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _determinePosition,
        label: const Text("CẬP NHẬT GPS"),
        icon: const Icon(Icons.refresh),
        backgroundColor: Colors.blueGrey[800],
      ),
    );
  }

  // Widget dùng chung để tạo khung (Card) cho giao diện
  Widget _buildCard(String title, IconData icon, Color color, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))
          ]
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ],
          ),
          const Divider(color: Colors.white10, height: 30),
          child,
        ],
      ),
    );
  }
}