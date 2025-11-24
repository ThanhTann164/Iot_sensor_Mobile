import 'package:flutter/material.dart';

/// Home Assistant Style Colors
class AppColors {
  // Background Colors - Home Assistant Dark Theme
  static const Color bgDark = Color(0xFF1E1E2E);
  static const Color bgCard = Color(0xFF2A2A3C);
  static const Color bgCardHover = Color(0xFF323248);
  
  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB4B4C6);
  static const Color textMuted = Color(0xFF8E8E9E);
  
  // Accent Colors - Pastel Blue/Green
  static const Color accentBlue = Color(0xFF6BA3D8);
  static const Color accentGreen = Color(0xFF7ED321);
  static const Color accentPurple = Color(0xFF9B59B6);
  static const Color accentOrange = Color(0xFFF39C12);
  static const Color accentRed = Color(0xFFE74C3C);
  static const Color accentYellow = Color(0xFFF1C40F);
  
  // Sensor Colors
  static const Color sensorTemperature = Color(0xFFE74C3C);
  static const Color sensorHumidity = Color(0xFF6BA3D8);
  static const Color sensorGas = Color(0xFFF39C12);
  static const Color sensorRain = Color(0xFF3498DB);
  static const Color sensorLight = Color(0xFFF1C40F);
  static const Color sensorMotion = Color(0xFF9B59B6);
  
  // Status Colors
  static const Color statusOn = Color(0xFF7ED321);
  static const Color statusOff = Color(0xFF8E8E9E);
  static const Color statusWarning = Color(0xFFF39C12);
  static const Color statusDanger = Color(0xFFE74C3C);
  
  // Border Colors
  static const Color borderColor = Color(0xFF3A3A4A);
  
  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentBlue, accentGreen],
  );
}


