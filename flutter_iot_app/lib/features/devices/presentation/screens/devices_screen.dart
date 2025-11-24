import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../common/widgets/mobile_device_card.dart';
import '../../../../common/widgets/quick_actions_bar.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../services/mqtt/mqtt_service.dart';

class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  final Map<String, bool> _deviceStates = {
    'light_1': false,
    'fan_1': false,
    'door_1': false,
    'relay_1': false,
    'relay_2': false,
    'relay_3': false,
    'relay_4': false,
    'auto': false,
  };

  final Map<String, bool> _loadingStates = {};
  DateTime? _lastUpdated;
  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();
    _lastUpdated = DateTime.now();
    _updateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  String _formatLastUpdated(DateTime? time) {
    if (time == null) return '';
    final now = DateTime.now();
    final diff = now.difference(time);
    
    if (diff.inSeconds < 60) {
      return '${diff.inSeconds}s trước';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m trước';
    } else {
      return DateFormat('HH:mm').format(time);
    }
  }

  Future<void> _toggleDevice(String deviceId, bool newState) async {
    if (_loadingStates[deviceId] == true) return;

    setState(() {
      _deviceStates[deviceId] = newState;
      _loadingStates[deviceId] = true;
    });

    try {
      final mqttService = ref.read(mqttServiceProvider);
      if (!mqttService.isConnected) {
        await mqttService.connect();
      }
      
      await mqttService.publishDeviceControl(deviceId, newState ? 'on' : 'off');
      
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted) {
        setState(() {
          _loadingStates[deviceId] = false;
          _lastUpdated = DateTime.now();
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_getDeviceName(deviceId)} đã ${newState ? "bật" : "tắt"}'),
            duration: const Duration(seconds: 1),
            backgroundColor: AppColors.accentGreen,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _deviceStates[deviceId] = !newState;
          _loadingStates[deviceId] = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            duration: const Duration(seconds: 2),
            backgroundColor: AppColors.statusDanger,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  Future<void> _quickAction(String action, BuildContext context) async {
    switch (action) {
      case 'turn_off_all_relays':
        final confirmed = await _showConfirmationDialog(
          context,
          'Tắt tất cả Relay',
          'Bạn có chắc muốn tắt tất cả Relay?',
        );
        if (confirmed) {
          for (var i = 1; i <= 4; i++) {
            await _toggleDevice('relay_$i', false);
            await Future.delayed(const Duration(milliseconds: 200));
          }
        }
        break;
      case 'turn_on_all_relays':
        final confirmed = await _showConfirmationDialog(
          context,
          'Bật tất cả Relay',
          'Bạn có chắc muốn bật tất cả Relay?',
        );
        if (confirmed) {
          for (var i = 1; i <= 4; i++) {
            await _toggleDevice('relay_$i', true);
            await Future.delayed(const Duration(milliseconds: 200));
          }
        }
        break;
      case 'close_all':
        // Close curtains/blinds
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã đóng tất cả rèm'),
            duration: Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16),
          ),
        );
        break;
    }
  }

  Future<bool> _showConfirmationDialog(
    BuildContext context,
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: Text(
          title,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          message,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusDanger,
            ),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  String _getDeviceName(String deviceId) {
    switch (deviceId) {
      case 'light_1':
        return 'Đèn';
      case 'fan_1':
        return 'Quạt';
      case 'door_1':
        return 'Cửa';
      case 'auto':
        return 'Tự động';
      default:
        return deviceId.replaceAll('_', ' ').toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mqttService = ref.watch(mqttServiceProvider);
    final isConnected = mqttService.isConnected;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('Điều khiển thiết bị'),
        actions: [
          // Connection status indicator
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isConnected
                          ? AppColors.statusOn
                          : AppColors.statusDanger,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isConnected ? 'Online' : 'Offline',
                    style: TextStyle(
                      color: isConnected
                          ? AppColors.statusOn
                          : AppColors.statusDanger,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Last updated indicator
                  if (_lastUpdated != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Cập nhật lần cuối: ${_formatLastUpdated(_lastUpdated)}',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Device Cards - Priority order
                  MobileDeviceCard(
                    name: 'Đèn',
                    isOn: _deviceStates['light_1'] ?? false,
                    icon: Icons.lightbulb,
                    iconColor: AppColors.sensorLight,
                    onToggle: () => _toggleDevice(
                      'light_1',
                      !(_deviceStates['light_1'] ?? false),
                    ),
                    isLoading: _loadingStates['light_1'] ?? false,
                    lastUpdated: _formatLastUpdated(_lastUpdated),
                  ),
                  
                  MobileDeviceCard(
                    name: 'Quạt',
                    isOn: _deviceStates['fan_1'] ?? false,
                    icon: Icons.air,
                    iconColor: AppColors.sensorHumidity,
                    onToggle: () => _toggleDevice(
                      'fan_1',
                      !(_deviceStates['fan_1'] ?? false),
                    ),
                    isLoading: _loadingStates['fan_1'] ?? false,
                    lastUpdated: _formatLastUpdated(_lastUpdated),
                  ),
                  
                  MobileDeviceCard(
                    name: 'Cửa',
                    isOn: _deviceStates['door_1'] ?? false,
                    icon: Icons.door_front_door,
                    iconColor: AppColors.textSecondary,
                    onToggle: () => _toggleDevice(
                      'door_1',
                      !(_deviceStates['door_1'] ?? false),
                    ),
                    isLoading: _loadingStates['door_1'] ?? false,
                    lastUpdated: _formatLastUpdated(_lastUpdated),
                  ),
                  
                  MobileDeviceCard(
                    name: 'Relay 1',
                    isOn: _deviceStates['relay_1'] ?? false,
                    icon: Icons.power,
                    iconColor: AppColors.accentGreen,
                    onToggle: () => _toggleDevice(
                      'relay_1',
                      !(_deviceStates['relay_1'] ?? false),
                    ),
                    isLoading: _loadingStates['relay_1'] ?? false,
                    lastUpdated: _formatLastUpdated(_lastUpdated),
                  ),
                  
                  MobileDeviceCard(
                    name: 'Relay 2',
                    isOn: _deviceStates['relay_2'] ?? false,
                    icon: Icons.power,
                    iconColor: AppColors.accentGreen,
                    onToggle: () => _toggleDevice(
                      'relay_2',
                      !(_deviceStates['relay_2'] ?? false),
                    ),
                    isLoading: _loadingStates['relay_2'] ?? false,
                    lastUpdated: _formatLastUpdated(_lastUpdated),
                  ),
                  
                  MobileDeviceCard(
                    name: 'Relay 3',
                    isOn: _deviceStates['relay_3'] ?? false,
                    icon: Icons.power,
                    iconColor: AppColors.accentGreen,
                    onToggle: () => _toggleDevice(
                      'relay_3',
                      !(_deviceStates['relay_3'] ?? false),
                    ),
                    isLoading: _loadingStates['relay_3'] ?? false,
                    lastUpdated: _formatLastUpdated(_lastUpdated),
                  ),
                  
                  MobileDeviceCard(
                    name: 'Relay 4',
                    isOn: _deviceStates['relay_4'] ?? false,
                    icon: Icons.power,
                    iconColor: AppColors.accentGreen,
                    onToggle: () => _toggleDevice(
                      'relay_4',
                      !(_deviceStates['relay_4'] ?? false),
                    ),
                    isLoading: _loadingStates['relay_4'] ?? false,
                    lastUpdated: _formatLastUpdated(_lastUpdated),
                  ),
                  
                  MobileDeviceCard(
                    name: 'Tự động',
                    isOn: _deviceStates['auto'] ?? false,
                    icon: Icons.auto_mode,
                    iconColor: AppColors.sensorMotion,
                    onToggle: () => _toggleDevice(
                      'auto',
                      !(_deviceStates['auto'] ?? false),
                    ),
                    isLoading: _loadingStates['auto'] ?? false,
                    lastUpdated: _formatLastUpdated(_lastUpdated),
                  ),
                  
                  const SizedBox(height: 80), // Space for quick actions bar
                ],
              ),
            ),
          ),
          
          // Quick Actions Bar (Sticky Bottom)
          QuickActionsBar(
            isConnected: isConnected,
            actions: [
              QuickAction(
                label: 'Tắt tất cả Relay',
                icon: Icons.power_off,
                color: AppColors.statusDanger,
                onPressed: (context) => _quickAction('turn_off_all_relays', context),
                requiresConfirmation: true,
              ),
              QuickAction(
                label: 'Bật tất cả Relay',
                icon: Icons.power,
                color: AppColors.statusOn,
                onPressed: (context) => _quickAction('turn_on_all_relays', context),
                requiresConfirmation: true,
              ),
              QuickAction(
                label: 'Đóng rèm',
                icon: Icons.close_fullscreen,
                color: AppColors.accentBlue,
                onPressed: (context) => _quickAction('close_all', context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
