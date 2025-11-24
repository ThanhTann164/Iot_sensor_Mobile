import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DeviceCard extends StatelessWidget {
  final String name;
  final bool isOn;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onToggle;

  const DeviceCard({
    super.key,
    required this.name,
    required this.isOn,
    required this.icon,
    required this.iconColor,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.bgCard,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isOn ? 'Đang bật' : 'Đang tắt',
                    style: TextStyle(
                      color: isOn ? AppColors.statusOn : AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: isOn,
              onChanged: (_) => onToggle(),
              activeColor: AppColors.statusOn,
            ),
          ],
        ),
      ),
    );
  }
}


