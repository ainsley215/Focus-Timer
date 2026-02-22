import 'package:flutter/material.dart';
import 'core/app_colors.dart';
import 'screens/timer_screen.dart';

void main() {
  runApp(const DeepWorkApp());
}

class DeepWorkApp extends StatelessWidget {
  const DeepWorkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Deep Work Timer',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'sans-serif',
      ),
      home: const TimerScreen(),
    );
  }
}