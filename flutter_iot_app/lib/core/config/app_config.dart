import 'package:flutter_dotenv/flutter_dotenv';

class AppConfig {
  // API Configuration
  static String get apiBaseUrl => dotenv.get('API_BASE_URL', fallback: 'http://localhost:5000');
  static int get apiTimeout => int.parse(dotenv.get('API_TIMEOUT', fallback: '30000'));

  // MQTT Configuration
  static String get mqttBroker => dotenv.get('MQTT_BROKER');
  static int get mqttPort => int.parse(dotenv.get('MQTT_PORT', fallback: '8883'));
  static String get mqttUsername => dotenv.get('MQTT_USERNAME');
  static String get mqttPassword => dotenv.get('MQTT_PASSWORD');
  static String get mqttClientId => dotenv.get('MQTT_CLIENT_ID', fallback: 'flutter_iot_app');

  // MQTT Topics
  static String get mqttTopicSensors => dotenv.get('MQTT_TOPIC_SENSORS', fallback: 'home/sensors/#');
  static String get mqttTopicDeviceState => dotenv.get('MQTT_TOPIC_DEVICE_STATE', fallback: 'home/device/state');
  static String get mqttTopicAlerts => dotenv.get('MQTT_TOPIC_ALERTS', fallback: 'home/alerts/#');
  static String get mqttTopicControl => dotenv.get('MQTT_TOPIC_CONTROL', fallback: 'home/device/control');

  // App Configuration
  static String get appName => dotenv.get('APP_NAME', fallback: 'Smart Home IoT');
  static String get appVersion => dotenv.get('APP_VERSION', fallback: '1.0.0');
}


