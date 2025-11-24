class SensorDataModel {
  final double? temperature;
  final double? humidity;
  final int? gas;
  final int? rain;
  final int? light;
  final int? motion;
  final DateTime timestamp;

  SensorDataModel({
    this.temperature,
    this.humidity,
    this.gas,
    this.rain,
    this.light,
    this.motion,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory SensorDataModel.fromJson(Map<String, dynamic> json) {
    return SensorDataModel(
      temperature: json['temp']?.toDouble() ?? 
                   json['temperature']?.toDouble() ??
                   (json['temperature'] is int ? json['temperature'].toDouble() : null),
      humidity: json['humidity']?.toDouble() ??
                 (json['humidity'] is int ? json['humidity'].toDouble() : null),
      gas: json['gas']?.toInt() ?? 
           json['gasADC']?.toInt() ??
           (json['gas'] is double ? json['gas'].toInt() : null),
      rain: json['rain']?.toInt() ?? 
            json['rainAnalog']?.toInt() ??
            (json['rain'] is double ? json['rain'].toInt() : null),
      light: json['light']?.toInt() ?? 
             json['lightADC']?.toInt() ??
             json['lightValue']?.toInt() ??
             (json['light'] is double ? json['light'].toInt() : null),
      motion: json['motion']?.toInt() ?? 
              json['pirState']?.toInt() ??
              json['state']?.toInt() ??
              (json['motion'] is double ? json['motion'].toInt() : null),
      timestamp: json['timestamp'] != null
          ? (json['timestamp'] is int 
              ? DateTime.fromMillisecondsSinceEpoch(json['timestamp'] * 1000)
              : DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temp': temperature,
      'humidity': humidity,
      'gas': gas,
      'rain': rain,
      'light': light,
      'motion': motion,
      'timestamp': timestamp.millisecondsSinceEpoch ~/ 1000,
    };
  }

  SensorDataModel copyWith({
    double? temperature,
    double? humidity,
    int? gas,
    int? rain,
    int? light,
    int? motion,
    DateTime? timestamp,
  }) {
    return SensorDataModel(
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      gas: gas ?? this.gas,
      rain: rain ?? this.rain,
      light: light ?? this.light,
      motion: motion ?? this.motion,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

