import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Khai báo biến toàn cục để dùng ngay khi khởi động
late SharedPreferences prefs;

Future<void> main() async {
  // Bắt buộc phải có để các plugin hệ thống (như SharedPreferences) sẵn sàng
  WidgetsFlutterBinding.ensureInitialized();
  
  // Tải dữ liệu từ ổ đĩa lên bộ nhớ đệm
  prefs = await SharedPreferences.getInstance();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GameSettingsPage(),
    );
  }
}

class GameSettingsPage extends StatefulWidget {
  const GameSettingsPage({super.key});

  @override
  State<GameSettingsPage> createState() => _GameSettingsPageState();
}

class _GameSettingsPageState extends State<GameSettingsPage> {
  // Khởi tạo giá trị trực tiếp từ prefs ngay khi tạo State
  late bool soundOn;
  late bool autoSave;
  late double volume;
  late int highScore;

  @override
  void initState() {
    super.initState();
    // Đọc dữ liệu đã lưu, nếu chưa có thì dùng giá trị mặc định
    soundOn = prefs.getBool('soundOn') ?? false;
    autoSave = prefs.getBool('autoSave') ?? false;
    volume = prefs.getDouble('volume') ?? 0.2;
    highScore = prefs.getInt('highScore') ?? 3500;
  }

  // Hàm lưu dữ liệu (Dùng async/await để đảm bảo ghi thành công)
  Future<void> _saveData() async {
    await prefs.setBool('soundOn', soundOn);
    await prefs.setBool('autoSave', autoSave);
    await prefs.setDouble('volume', volume);
    await prefs.setInt('highScore', highScore);
    debugPrint("Lưu thành công: Volume = $volume");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cấu hình game đố vui"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== ÂM THANH =====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Âm thanh"),
                Checkbox(
                  value: soundOn,
                  onChanged: (v) {
                    setState(() {
                      soundOn = v!;
                    });
                    _saveData();
                  },
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ===== ĐIỂM CAO NHẤT =====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Điểm cao nhất"),
                Text(highScore.toString()),
              ],
            ),

            const SizedBox(height: 10),

            // ===== AUTO SAVE =====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Tự động lưu game"),
                Checkbox(
                  value: autoSave,
                  onChanged: (v) {
                    setState(() {
                      autoSave = v!;
                    });
                    _saveData();
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ===== VOLUME =====
            // Hiển thị phần trăm theo thời gian thực
            Text("Volume: ${(volume * 100).round()}%"),
            Slider(
              value: volume,
              min: 0,
              max: 1,
              divisions: 100,
              onChanged: (v) {
                setState(() {
                  volume = v;
                });
                // LƯU NGAY LẬP TỨC: Dù bạn tắt app khi đang kéo cũng không bị mất
                _saveData();
              },
            ),
          ],
        ),
      ),
    );
  }
}
