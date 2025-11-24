import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_colors.dart';

class TemperatureGauge extends StatelessWidget {
  final double? temperature;
  final double minTemp;
  final double maxTemp;

  const TemperatureGauge({
    super.key,
    required this.temperature,
    this.minTemp = 0,
    this.maxTemp = 50,
  });

  @override
  Widget build(BuildContext context) {
    final temp = temperature ?? 0.0;
    final percentage = ((temp - minTemp) / (maxTemp - minTemp)).clamp(0.0, 1.0);
    
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          CustomPaint(
            size: const Size(180, 180),
            painter: _GaugePainter(
              progress: percentage,
              color: AppColors.sensorTemperature,
            ),
          ),
          // Temperature text
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                temperature != null ? '${temp.toStringAsFixed(1)}' : '--',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Text(
                '°C',
                style: TextStyle(
                  fontSize: 24,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  _GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.2)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 10;

    // Background arc (270 degrees, from -135 to 135)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.75, // -135 degrees
      math.pi * 1.5, // 270 degrees
      false,
      paint,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.75,
      math.pi * 1.5 * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}


