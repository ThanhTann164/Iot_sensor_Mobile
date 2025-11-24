class AppConstants {
  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
  static const String userNameKey = 'user_name';

  // Chart Time Ranges
  static const List<String> chartTimeRanges = ['1h', '6h', '24h', '7d'];
  
  // Device Types
  static const String deviceTypeLight = 'light';
  static const String deviceTypeFan = 'fan';
  static const String deviceTypeDoor = 'door';
  static const String deviceTypeRelay = 'relay';
  static const String deviceTypeAuto = 'auto';

  // Sensor Types
  static const String sensorTypeTemperature = 'temperature';
  static const String sensorTypeHumidity = 'humidity';
  static const String sensorTypeGas = 'gas';
  static const String sensorTypeRain = 'rain';
  static const String sensorTypeLight = 'light';
  static const String sensorTypeMotion = 'motion';

  // Alert Types
  static const String alertTypeGas = 'gas';
  static const String alertTypeFire = 'fire';
  static const String alertTypeMotion = 'motion';
  static const String alertTypeRain = 'rain';
}


