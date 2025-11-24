import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/sensor_data_model.dart';
import '../../../../services/mqtt/mqtt_service.dart';

class DashboardState {
  final SensorDataModel? sensorData;
  final bool isLoading;
  final String? error;

  DashboardState({
    this.sensorData,
    this.isLoading = false,
    this.error,
  });

  DashboardState copyWith({
    SensorDataModel? sensorData,
    bool? isLoading,
    String? error,
  }) {
    return DashboardState(
      sensorData: sensorData ?? this.sensorData,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final MQTTService _mqttService;
  StreamSubscription<SensorDataModel>? _sensorSubscription;

  DashboardNotifier(this._mqttService) : super(DashboardState()) {
    _subscribeToSensorData();
    _connectMQTT();
  }

  Future<void> _connectMQTT() async {
    if (!_mqttService.isConnected) {
      await _mqttService.connect();
    }
  }

  void _subscribeToSensorData() {
    _sensorSubscription = _mqttService.sensorStream.listen(
      (sensorData) {
        state = state.copyWith(sensorData: sensorData);
      },
      onError: (error) {
        state = state.copyWith(error: error.toString());
      },
    );
  }

  @override
  void dispose() {
    _sensorSubscription?.cancel();
    super.dispose();
  }
}

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final mqttService = ref.watch(mqttServiceProvider);
  return DashboardNotifier(mqttService);
});
