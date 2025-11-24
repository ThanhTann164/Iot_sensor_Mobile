import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/alert_model.dart';
import '../../../../services/mqtt/mqtt_service.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  final List<AlertModel> _alerts = [];
  StreamSubscription<AlertModel>? _alertSubscription;

  @override
  void initState() {
    super.initState();
    _subscribeToAlerts();
  }

  void _subscribeToAlerts() {
    final mqttService = ref.read(mqttServiceProvider);
    _alertSubscription = mqttService.alertStream.listen((alert) {
      setState(() {
        _alerts.insert(0, alert);
      });
      
      // Show dialog for critical alerts
      if (alert.severity == 'critical' || alert.severity == 'high') {
        _showAlertDialog(alert);
      }
    });
  }

  void _showAlertDialog(AlertModel alert) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_getAlertTitle(alert.type)),
        content: Text(alert.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  String _getAlertTitle(String type) {
    switch (type) {
      case 'gas':
        return 'Cảnh báo khí gas';
      case 'fire':
        return 'Cảnh báo cháy';
      case 'motion':
        return 'Phát hiện chuyển động';
      case 'rain':
        return 'Cảnh báo mưa';
      default:
        return 'Cảnh báo';
    }
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.yellow;
      default:
        return Colors.blue;
    }
  }

  @override
  void dispose() {
    _alertSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cảnh báo'),
      ),
      body: _alerts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 100,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có cảnh báo',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _alerts.length,
              itemBuilder: (context, index) {
                final alert = _alerts[index];
                return Card(
                  color: _getSeverityColor(alert.severity).withOpacity(0.1),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getSeverityColor(alert.severity),
                      child: const Icon(Icons.warning, color: Colors.white),
                    ),
                    title: Text(_getAlertTitle(alert.type)),
                    subtitle: Text(alert.message),
                    trailing: Text(
                      _formatTime(alert.timestamp),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} giờ trước';
    } else {
      return '${difference.inDays} ngày trước';
    }
  }
}


