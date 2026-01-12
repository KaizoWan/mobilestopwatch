import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fit Stopwatch',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050505),
        useMaterial3: true,
      ),
      home: const StopwatchPage(),
    );
  }
}

class StopwatchPage extends StatefulWidget {
  const StopwatchPage({super.key});

  @override
  State<StopwatchPage> createState() => _StopwatchPageState();
}

class _StopwatchPageState extends State<StopwatchPage> {
  final Stopwatch _stopwatch = Stopwatch();
  late Timer _timer;
  String _formattedTime = "00:00:00";

  @override
  void dispose() {
    if (_timer.isActive) _timer.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      setState(() {
        _formattedTime = _formatTime(_stopwatch.elapsedMilliseconds);
      });
    });
  }

  void _handleStartStop() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _timer.cancel();
    } else {
      _stopwatch.start();
      _startTimer();
    }
    setState(() {});
  }

  void _handleReset() {
    _stopwatch.reset();
    _stopwatch.stop();
    if (_timer.isActive) _timer.cancel();
    setState(() {
      _formattedTime = "00:00:00";
    });
  }

  String _formatTime(int milliseconds) {
    int hundreds = (milliseconds / 10).truncate();
    int seconds = (hundreds / 100).truncate();
    int minutes = (seconds / 60).truncate();

    String minutesStr = (minutes % 60).toString().padLeft(2, '0');
    String secondsStr = (seconds % 60).toString().padLeft(2, '0');
    String hundredsStr = (hundreds % 100).toString().padLeft(2, '0');

    return "$minutesStr:$secondsStr:$hundredsStr";
  }

  @override
  Widget build(BuildContext context) {
    // Definisi Warna Tema Neon
    final neonCyan = const Color(0xFF00E5FF);
    final neonOrange = const Color(0xFFFF9E80);
    
    // Mengambil lebar layar HP agar ukuran container dinamis
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.3,
            colors: [
              Color(0xFF1F1F1F),
              Color(0xFF000000),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              
              // --- BAGIAN 1: DISPLAY WAKTU (Bentuk Kapsul/Pill) ---
              Expanded(
                flex: 6,
                child: Center(
                  child: Container(
                    // Lebar 90% dari layar, Tinggi fix agar proporsional
                    width: screenWidth * 0.90, 
                    height: 220, 
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      // KUNCI PERUBAHAN: Radius circular besar membuat ujungnya 
                      // menjadi setengah lingkaran sempurna (Kapsul), bukan lonjong.
                      borderRadius: BorderRadius.circular(100), 
                      border: Border.all(
                        color: neonCyan.withOpacity(0.5),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: neonCyan.withOpacity(0.15),
                          blurRadius: 40,
                          spreadRadius: -5,
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "STOPWATCH",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            letterSpacing: 6,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formattedTime,
                          style: TextStyle(
                            fontSize: 64, // Sedikit dikecilkan agar 'fit' di kapsul
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            shadows: [
                              Shadow(
                                color: neonCyan.withOpacity(0.6),
                                blurRadius: 25,
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // --- BAGIAN 2: TOMBOL KONTROL ---
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // BUTTON RESET
                      _buildAestheticButton(
                        label: "RESET",
                        icon: Icons.refresh,
                        color: neonOrange,
                        onTap: _handleReset,
                        isFilled: false,
                      ),

                      const SizedBox(width: 25),

                      // BUTTON PLAY/PAUSE
                      _buildAestheticButton(
                        label: _stopwatch.isRunning ? "PAUSE" : "PLAY",
                        icon: _stopwatch.isRunning ? Icons.pause : Icons.play_arrow,
                        color: neonCyan,
                        onTap: _handleStartStop,
                        isFilled: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAestheticButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required bool isFilled,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 140,
        height: 60, // Tinggi tombol sedikit ditambah biar gagah
        decoration: BoxDecoration(
          color: isFilled ? color.withOpacity(0.2) : Colors.transparent,
          // Tombol kotak tapi sudutnya tumpul (tidak tajam)
          borderRadius: BorderRadius.circular(20), 
          border: Border.all(
            color: color.withOpacity(isFilled ? 0 : 0.6),
            width: 2,
          ),
          boxShadow: isFilled
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 2,
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isFilled ? color : color.withOpacity(0.8), size: 26),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: isFilled ? Colors.white : color.withOpacity(0.9),
                fontWeight: FontWeight.w600,
                fontSize: 15,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}