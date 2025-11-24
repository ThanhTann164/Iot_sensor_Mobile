class DeviceStateModel {
  final String device;
  final String state;
  final DateTime timestamp;

  DeviceStateModel({
    required this.device,
    required this.state,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory DeviceStateModel.fromJson(Map<String, dynamic> json) {
    return DeviceStateModel(
      device: json['device'] as String,
      state: json['state'] as String,
      timestamp: json['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['timestamp'] * 1000)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device': device,
      'state': state,
      'timestamp': timestamp.millisecondsSinceEpoch ~/ 1000,
    };
  }
}


