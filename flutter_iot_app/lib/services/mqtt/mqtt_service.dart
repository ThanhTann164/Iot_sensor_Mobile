import 'dart:async';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../../core/config/app_config.dart';
import '../../core/utils/logger.dart';
import '../../data/models/sensor_data_model.dart';
import '../../data/models/device_state_model.dart';
import '../../data/models/alert_model.dart';

class MQTTService {
  MQTTServerClient? _client;
  final _sensorController = StreamController<SensorDataModel>.broadcast();
  final _deviceStateController = StreamController<DeviceStateModel>.broadcast();
  final _alertController = StreamController<AlertModel>.broadcast();
  bool _isConnected = false;

  // Streams
  Stream<SensorDataModel> get sensorStream => _sensorController.stream;
  Stream<DeviceStateModel> get deviceStateStream => _deviceStateController.stream;
  Stream<AlertModel> get alertStream => _alertController.stream;

  bool get isConnected => _isConnected;

  Future<bool> connect() async {
    try {
      _client = MQTTServerClient.withPort(
        AppConfig.mqttBroker,
        AppConfig.mqttClientId,
        AppConfig.mqttPort,
      );

      _client!.logging(on: true);
      _client!.keepAlivePeriod = 20;
      _client!.onConnected = _onConnected;
      _client!.onDisconnected = _onDisconnected;
      _client!.onSubscribed = _onSubscribed;
      _client!.onAutoReconnect = _onAutoReconnect;

      final connMessage = MqttConnectMessage()
          .withClientIdentifier(AppConfig.mqttClientId)
          .startClean()
          .authenticateAs(AppConfig.mqttUsername, AppConfig.mqttPassword)
          .withWillQos(MqttQos.atLeastOnce);

      _client!.connectionMessage = connMessage;

      // Set secure if needed
      if (AppConfig.mqttPort == 8883) {
        _client!.secure = true;
        _client!.onBadCertificate = (dynamic certificate) => true;
      }

      appLogger.i('Connecting to MQTT broker...');
      await _client!.connect();

      if (_client!.connectionStatus?.state == MqttConnectionState.connected) {
        _isConnected = true;
        _subscribeToTopics();
        _setupMessageHandlers();
        appLogger.i('MQTT Connected successfully');
        return true;
      } else {
        appLogger.e('MQTT Connection failed');
        return false;
      }
    } catch (e) {
      appLogger.e('MQTT Connection error: $e');
      return false;
    }
  }

  void _onConnected() {
    appLogger.i('MQTT Client connected');
    _isConnected = true;
  }

  void _onDisconnected() {
    appLogger.w('MQTT Client disconnected');
    _isConnected = false;
    // Auto reconnect after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (!_isConnected) {
        connect();
      }
    });
  }

  void _onSubscribed(String topic) {
    appLogger.i('Subscribed to topic: $topic');
  }

  void _onAutoReconnect() {
    appLogger.i('MQTT Auto reconnecting...');
  }

  void _subscribeToTopics() {
    _client!.subscribe(AppConfig.mqttTopicSensors, MqttQos.atLeastOnce);
    _client!.subscribe(AppConfig.mqttTopicDeviceState, MqttQos.atLeastOnce);
    _client!.subscribe(AppConfig.mqttTopicAlerts, MqttQos.atLeastOnce);
    
    // Also subscribe to legacy topics from your backend
    _client!.subscribe('fulloption', MqttQos.atLeastOnce);
    _client!.subscribe('rainSensor', MqttQos.atLeastOnce);
    _client!.subscribe('mq2Sensor', MqttQos.atLeastOnce);
    _client!.subscribe('dht22Sensor', MqttQos.atLeastOnce);
    _client!.subscribe('lightSensor', MqttQos.atLeastOnce);
    _client!.subscribe('pirSensor', MqttQos.atLeastOnce);
  }

  void _setupMessageHandlers() {
    _client!.updates?.listen((List<MqttReceivedMessage<MqttMessage?>>? messages) {
      final recMess = messages![0].payload as MqttPublishMessage;
      final topic = messages[0].topic;
      final payload = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

      appLogger.d('Received message on topic: $topic');
      appLogger.d('Payload: $payload');

      try {
        final jsonData = Map<String, dynamic>.from(
          payload.split(',').fold<Map<String, dynamic>>(
            {},
            (map, item) {
              final parts = item.split(':');
              if (parts.length == 2) {
                map[parts[0].trim()] = parts[1].trim();
              }
              return map;
            },
          ),
        );

        // Try to parse as JSON first
        try {
          final json = Map<String, dynamic>.from(
            payload.startsWith('{') ? 
              Map<String, dynamic>.from(
                payload.replaceAll('{', '').replaceAll('}', '').split(',').fold<Map<String, dynamic>>(
                  {},
                  (map, item) {
                    final parts = item.split(':');
                    if (parts.length == 2) {
                      final key = parts[0].trim().replaceAll('"', '');
                      final value = parts[1].trim().replaceAll('"', '');
                      map[key] = double.tryParse(value) ?? int.tryParse(value) ?? value;
                    }
                    return map;
                  },
                ),
              ) : jsonData,
          );

          _handleMessage(topic, json);
        } catch (e) {
          // If JSON parsing fails, try to parse as sensor data
          _handleSensorMessage(topic, jsonData);
        }
      } catch (e) {
        appLogger.e('Error parsing MQTT message: $e');
      }
    });
  }

  void _handleMessage(String topic, Map<String, dynamic> json) {
    if (topic.contains('sensor') || topic == 'fulloption' || 
        topic == 'rainSensor' || topic == 'mq2Sensor' || 
        topic == 'dht22Sensor' || topic == 'lightSensor') {
      _handleSensorMessage(topic, json);
    } else if (topic.contains('device') || topic.contains('state')) {
      _handleDeviceStateMessage(topic, json);
    } else if (topic.contains('alert')) {
      _handleAlertMessage(topic, json);
    }
  }

  void _handleSensorMessage(String topic, Map<String, dynamic> json) {
    try {
      final sensorData = SensorDataModel.fromJson(json);
      _sensorController.add(sensorData);
    } catch (e) {
      appLogger.e('Error parsing sensor data: $e');
    }
  }

  void _handleDeviceStateMessage(String topic, Map<String, dynamic> json) {
    try {
      final deviceState = DeviceStateModel.fromJson(json);
      _deviceStateController.add(deviceState);
    } catch (e) {
      appLogger.e('Error parsing device state: $e');
    }
  }

  void _handleAlertMessage(String topic, Map<String, dynamic> json) {
    try {
      final alert = AlertModel.fromJson(json);
      _alertController.add(alert);
    } catch (e) {
      appLogger.e('Error parsing alert: $e');
    }
  }

  Future<void> publishDeviceControl(String device, String state) async {
    if (!_isConnected || _client == null) {
      appLogger.e('MQTT not connected');
      return;
    }

    final builder = MqttClientPayloadBuilder();
    final payload = '{"device": "$device", "state": "$state"}';
    builder.addString(payload);

    _client!.publishMessage(
      AppConfig.mqttTopicControl,
      MqttQos.atLeastOnce,
      builder.payload!,
    );

    appLogger.i('Published control: $device -> $state');
  }

  void disconnect() {
    _client?.disconnect();
    _isConnected = false;
  }

  void dispose() {
    disconnect();
    _sensorController.close();
    _deviceStateController.close();
    _alertController.close();
  }
}

final mqttServiceProvider = Provider<MQTTService>((ref) {
  final service = MQTTService();
  ref.onDispose(() => service.dispose());
  return service;
});


