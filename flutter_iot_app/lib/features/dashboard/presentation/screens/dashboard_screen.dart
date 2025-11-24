import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../../common/widgets/temperature_gauge.dart';
import '../../../../common/widgets/sensor_card.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../data/models/sensor_data_model.dart';
import '../providers/dashboard_provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  SensorDataModel? _sensorData;
  bool _isLoading = true;
  Timer? _updateTimer;
  List<ChartData> _temperatureData = [];
  List<ChartData> _humidityData = [];

  @override
  void initState() {
    super.initState();
    _loadSensorData();
    _startAutoUpdate();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadSensorData() async {
    try {
      final hostname = '192.168.1.193';
      final url = Uri.parse('http://$hostname:5000/api/data');
      
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        SensorDataModel? parsedData;
        if (data['dht22Sensor'] != null) {
          parsedData = SensorDataModel.fromJson({
            ...data['dht22Sensor'],
            'gas': data['mq2Sensor']?['gasADC'],
            'rain': data['rainSensor']?['rainAnalog'],
            'light': data['lightSensor']?['lightADC'] ?? data['lightSensor']?['lightValue'],
            'motion': data['pirSensor']?['pirState'],
          });
        } else if (data['fulloption'] != null) {
          parsedData = SensorDataModel.fromJson(data['fulloption']);
        }

        if (mounted && parsedData != null) {
          setState(() {
            _sensorData = parsedData;
            _isLoading = false;
            
            // Add to chart data
            final now = DateTime.now();
            if (parsedData.temperature != null) {
              _temperatureData.add(ChartData(now, parsedData.temperature!));
              if (_temperatureData.length > 20) _temperatureData.removeAt(0);
            }
            if (parsedData.humidity != null) {
              _humidityData.add(ChartData(now, parsedData.humidity!));
              if (_humidityData.length > 20) _humidityData.removeAt(0);
            }
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _startAutoUpdate() {
    _updateTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _loadSensorData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);
    
    // Use MQTT data if available, otherwise use API data
    final displayData = dashboardState.sensorData ?? _sensorData ?? SensorDataModel(
      temperature: null,
      humidity: null,
      gas: null,
      rain: null,
      light: null,
      motion: null,
    );

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Navigate to settings
            },
          ),
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () {
              // Toggle theme (future)
            },
          ),
        ],
      ),
      body: _isLoading && displayData.temperature == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadSensorData,
              color: AppColors.accentBlue,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Temperature Gauge
                    Center(
                      child: TemperatureGauge(
                        temperature: displayData.temperature,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Sensor Cards Grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.85,
                      children: [
                        SensorCard(
                          title: 'Độ ẩm',
                          value: displayData.humidity?.toStringAsFixed(1) ?? '--',
                          unit: '%',
                          subtitle: displayData.humidity != null
                              ? (displayData.humidity! > 80 ? 'Cao' : 'Bình thường')
                              : '--',
                          icon: Icons.water_drop,
                          iconColor: AppColors.sensorHumidity,
                        ),
                        SensorCard(
                          title: 'Khí Gas',
                          value: displayData.gas?.toString() ?? '--',
                          unit: 'ADC',
                          subtitle: displayData.gas != null
                              ? (displayData.gas! > 2000 ? 'ADC · Danger' : 'ADC · Safe')
                              : '--',
                          icon: Icons.air,
                          iconColor: AppColors.sensorGas,
                        ),
                        SensorCard(
                          title: 'Mưa',
                          value: displayData.rain?.toString() ?? '--',
                          unit: 'ADC',
                          subtitle: displayData.rain != null
                              ? (displayData.rain! < 2000 ? 'Rain' : 'Dry')
                              : '--',
                          icon: Icons.cloud,
                          iconColor: AppColors.sensorRain,
                        ),
                        SensorCard(
                          title: 'Ánh sáng',
                          value: displayData.light?.toString() ?? '--',
                          unit: 'ADC',
                          subtitle: displayData.light != null ? 'Bright' : '--',
                          icon: Icons.lightbulb,
                          iconColor: AppColors.sensorLight,
                        ),
                        SensorCard(
                          title: 'Chuyển động',
                          value: displayData.motion == 1 ? 'Có' : 'Không',
                          unit: '',
                          subtitle: displayData.motion == 1 ? 'Detected' : 'None',
                          icon: Icons.directions_walk,
                          iconColor: AppColors.sensorMotion,
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Charts Section
                    if (_temperatureData.isNotEmpty || _humidityData.isNotEmpty) ...[
                      _buildChartCard(
                        'Nhiệt độ',
                        '°C',
                        _temperatureData,
                        AppColors.sensorTemperature,
                      ),
                      const SizedBox(height: 16),
                      _buildChartCard(
                        'Độ ẩm',
                        '%',
                        _humidityData,
                        AppColors.sensorHumidity,
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildChartCard(String title, String unit, List<ChartData> data, Color color) {
    if (data.isEmpty) return const SizedBox.shrink();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: SfCartesianChart(
                backgroundColor: Colors.transparent,
                plotAreaBackgroundColor: Colors.transparent,
                primaryXAxis: DateTimeAxis(
                  dateFormat: null,
                  intervalType: DateTimeIntervalType.minutes,
                  labelStyle: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                  majorGridLines: const MajorGridLines(
                    color: AppColors.borderColor,
                    width: 0.5,
                  ),
                ),
                primaryYAxis: NumericAxis(
                  labelStyle: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                  majorGridLines: const MajorGridLines(
                    color: AppColors.borderColor,
                    width: 0.5,
                  ),
                ),
                series: <LineSeries<ChartData, DateTime>>[
                  LineSeries<ChartData, DateTime>(
                    dataSource: data,
                    xValueMapper: (ChartData data, _) => data.time,
                    yValueMapper: (ChartData data, _) => data.value,
                    color: color,
                    width: 2,
                    markerSettings: const MarkerSettings(
                      isVisible: false,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChartData {
  final DateTime time;
  final double value;

  ChartData(this.time, this.value);
}


