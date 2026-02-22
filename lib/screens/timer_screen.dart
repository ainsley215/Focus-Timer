import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../core/app_colors.dart';
import '../widgets/neumorphic_container.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  // --- Timer Logic Variables ---
  Timer? _timer;
  int _remainingSeconds = 25 * 60;
  final int _totalSeconds = 25 * 60;
  bool _isPlaying = false;

  final AudioPlayer _backgroundPlayer = AudioPlayer();
  final AudioPlayer _alarmPlayer = AudioPlayer();
  String? _currentSound;

  void _changePreset(int minutes) {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = minutes * 60;
      _isPlaying = false;
    });
  }

  void _playAmbientSound(String fileName) async {
    if (_currentSound == fileName) {
      await _backgroundPlayer.stop();
      setState(() => _currentSound = null);
    } else {
      await _backgroundPlayer.stop();
      await _backgroundPlayer.setReleaseMode(
        ReleaseMode.loop,
      );
      await _backgroundPlayer.play(AssetSource('sounds/$fileName'));
      setState(() => _currentSound = fileName);
    }
  }

  void _toggleTimer() {
    if (_isPlaying) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            _timer?.cancel();
            _isPlaying = false;
          }
        });
      });
    }
    setState(() {
      _isPlaying = !_isPlaying;
    });

    if (_remainingSeconds > 0) {
      _remainingSeconds--;
    } else {
      _timer?.cancel();
      _isPlaying = false;
      _alarmPlayer.play(AssetSource('sounds/alarm.mp3'));
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _totalSeconds;
      _isPlaying = false;
    });
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSecs = seconds % 60;
    return "${minutes.toString().padLeft(2, '0')}:${remainingSecs.toString().padLeft(2, '0')}";
  }

  double _getPercent() {
    double percent = _remainingSeconds / _totalSeconds;
    return percent.clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _backgroundPlayer.dispose();
    _alarmPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mendapatkan ukuran layar
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    
    // Menentukan ukuran responsif
    double titleFontSize = screenWidth * 0.045;
    double timeFontSize = screenWidth * 0.12;
    double statusFontSize = screenWidth * 0.03;
    double circularRadius = screenWidth * 0.35;
    double iconSize = screenWidth * 0.06;
    double playIconSize = screenWidth * 0.1;
    double buttonPadding = screenWidth * 0.05;
    double bottomSheetHeight = screenHeight * 0.4;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: screenHeight * 0.05),
            Text(
              "DEEP WORK",
              style: GoogleFonts.montserrat(
                fontSize: titleFontSize.clamp(16, 24),
                fontWeight: FontWeight.bold,
                letterSpacing: 6,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),

            // --- UI Timer ---
            NeumorphicContainer(
              padding: buttonPadding,
              shape: BoxShape.circle,
              child: CircularPercentIndicator(
                radius: circularRadius.clamp(80, 180),
                lineWidth: screenWidth * 0.03,
                percent: _getPercent(),
                animation: true,
                animateFromLastPercent: true,
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatTime(_remainingSeconds),
                      style: GoogleFonts.notoSans(
                        fontSize: timeFontSize.clamp(40, 70),
                        fontWeight: FontWeight.w200,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      _isPlaying ? "FOCUSING" : "READY",
                      style: GoogleFonts.montserrat(
                        fontSize: statusFontSize.clamp(10, 14),
                        letterSpacing: 2,
                        color: _isPlaying
                            ? AppColors.accentBlue
                            : AppColors.textPrimary.withOpacity(0.5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                circularStrokeCap: CircularStrokeCap.round,
                backgroundColor: Colors.transparent,
                progressColor: AppColors.accentBlue,
              ),
            ),

            const Spacer(),

            // --- Control Buttons ---
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.05,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Tombol Reset
                  GestureDetector(
                    onTap: _resetTimer,
                    child: NeumorphicContainer(
                      padding: buttonPadding * 0.8,
                      shape: BoxShape.circle,
                      child: Icon(
                        Icons.refresh,
                        size: iconSize.clamp(20, 30),
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  
                  // Preset Buttons Row
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildPresetButton("25m", 25, screenWidth),
                        SizedBox(width: screenWidth * 0.02),
                        _buildPresetButton("45m", 45, screenWidth),
                        SizedBox(width: screenWidth * 0.02),
                        _buildPresetButton("60m", 60, screenWidth),
                      ],
                    ),
                  ),

                  // Tombol Play/Pause
                  GestureDetector(
                    onTap: _toggleTimer,
                    child: NeumorphicContainer(
                      padding: buttonPadding,
                      isPressed: _isPlaying,
                      shape: BoxShape.circle,
                      child: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        size: playIconSize.clamp(30, 50),
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ),

                  // Tombol Menu
                  GestureDetector(
                    onTap: _showSettings,
                    child: NeumorphicContainer(
                      padding: buttonPadding * 0.8,
                      shape: BoxShape.circle,
                      child: Icon(
                        Icons.more_vert,
                        size: iconSize.clamp(20, 30),
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettings() {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(screenWidth * 0.05),
          height: screenHeight * 0.4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "SOUNDSCAPE",
                style: GoogleFonts.montserrat(
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: screenHeight * 0.03),

              // Pilihan Suara
              _buildSoundOption(
                "Rainy Day",
                Icons.cloudy_snowing,
                "rainy_day.mp3",
                screenWidth,
              ),
              SizedBox(height: screenHeight * 0.02),
              _buildSoundOption(
                "Coffee Shop",
                Icons.coffee,
                "coffee_shop.mp3",
                screenWidth,
              ),
              SizedBox(height: screenHeight * 0.02),
              _buildSoundOption(
                "Forest Birds",
                Icons.wb_twilight,
                "forest_bird.mp3",
                screenWidth,
              ),

              const Spacer(),
              Center(
                child: Text(
                  "Versi 1.0.0",
                  style: TextStyle(
                    color: AppColors.textPrimary.withOpacity(0.4),
                    fontSize: screenWidth * 0.02,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSoundOption(String title, IconData icon, String fileName, double screenWidth) {
    bool isThisPlaying = _currentSound == fileName;

    return GestureDetector(
      onTap: () => _playAmbientSound(fileName),
      child: NeumorphicContainer(
        padding: screenWidth * 0.03,
        isPressed: isThisPlaying,
        child: Row(
          children: [
            Icon(
              icon,
              size: screenWidth * 0.05,
              color: isThisPlaying
                  ? AppColors.accentBlue
                  : AppColors.textPrimary,
            ),
            SizedBox(width: screenWidth * 0.04),
            Text(
              title,
              style: GoogleFonts.montserrat(
                fontSize: screenWidth * 0.035,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Icon(
              isThisPlaying ? Icons.stop_circle : Icons.play_arrow_rounded,
              size: screenWidth * 0.05,
              color: AppColors.accentBlue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetButton(String label, int mins, double screenWidth) {
    return GestureDetector(
      onTap: () => _changePreset(mins),
      child: NeumorphicContainer(
        padding: screenWidth * 0.02,
        child: Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: screenWidth * 0.03,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}