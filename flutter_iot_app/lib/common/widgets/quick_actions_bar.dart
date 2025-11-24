import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class QuickActionsBar extends StatelessWidget {
  final List<QuickAction> actions;
  final bool isConnected;

  const QuickActionsBar({
    super.key,
    required this.actions,
    this.isConnected = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: actions.map((action) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _QuickActionButton(
                  action: action,
                  isConnected: isConnected,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final QuickAction action;
  final bool isConnected;

  const _QuickActionButton({
    required this.action,
    required this.isConnected,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = !isConnected || action.isLoading;

    return InkWell(
      onTap: isDisabled ? null : () => action.onPressed(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isDisabled
              ? AppColors.bgCardHover
              : (action.color ?? AppColors.accentBlue).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDisabled
                ? AppColors.borderColor
                : (action.color ?? AppColors.accentBlue).withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (action.isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                action.icon,
                color: isDisabled
                    ? AppColors.textMuted
                    : (action.color ?? AppColors.accentBlue),
                size: 24,
              ),
            const SizedBox(height: 4),
            Text(
              action.label,
              style: TextStyle(
                color: isDisabled ? AppColors.textMuted : AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class QuickAction {
  final String label;
  final IconData icon;
  final Function(BuildContext) onPressed;
  final Color? color;
  final bool isLoading;
  final bool requiresConfirmation;

  QuickAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color,
    this.isLoading = false,
    this.requiresConfirmation = false,
  });
}


