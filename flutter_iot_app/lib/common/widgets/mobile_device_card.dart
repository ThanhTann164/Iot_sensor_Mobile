import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MobileDeviceCard extends StatefulWidget {
  final String name;
  final bool isOn;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onToggle;
  final List<DeviceAction>? actions;
  final String? lastUpdated;
  final bool isLoading;

  const MobileDeviceCard({
    super.key,
    required this.name,
    required this.isOn,
    required this.icon,
    required this.iconColor,
    required this.onToggle,
    this.actions,
    this.lastUpdated,
    this.isLoading = false,
  });

  @override
  State<MobileDeviceCard> createState() => _MobileDeviceCardState();
}

class _MobileDeviceCardState extends State<MobileDeviceCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final hasActions = widget.actions != null && widget.actions!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.bgCard,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header với icon và toggle
            InkWell(
              onTap: hasActions ? () => setState(() => _isExpanded = !_isExpanded) : null,
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Icon lớn (40px)
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: widget.iconColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: widget.isLoading
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              widget.icon,
                              color: widget.iconColor,
                              size: 32,
                            ),
                    ),
                    const SizedBox(width: 16),
                    // Title và status
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.name,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              // Status badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: widget.isOn
                                      ? AppColors.statusOn.withOpacity(0.2)
                                      : AppColors.statusOff.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  widget.isOn ? 'Đang bật' : 'Đang tắt',
                                  style: TextStyle(
                                    color: widget.isOn
                                        ? AppColors.statusOn
                                        : AppColors.textMuted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              if (widget.lastUpdated != null) ...[
                                const SizedBox(width: 8),
                                Text(
                                  widget.lastUpdated!,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Toggle switch lớn
                    Transform.scale(
                      scale: 1.1,
                      child: Switch(
                        value: widget.isOn,
                        onChanged: widget.isLoading ? null : (_) => widget.onToggle(),
                        activeColor: AppColors.statusOn,
                      ),
                    ),
                    if (hasActions)
                      Icon(
                        _isExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        color: AppColors.textMuted,
                      ),
                  ],
                ),
              ),
            ),
            
            // Expanded actions
            if (_isExpanded && hasActions)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  children: widget.actions!.map((action) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: action.isLoading ? null : action.onPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: action.color ?? AppColors.accentBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: action.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (action.icon != null) ...[
                                      Icon(action.icon, size: 20),
                                      const SizedBox(width: 8),
                                    ],
                                    Text(
                                      action.label,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DeviceAction {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color? color;
  final bool isLoading;

  DeviceAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
    this.isLoading = false,
  });
}


