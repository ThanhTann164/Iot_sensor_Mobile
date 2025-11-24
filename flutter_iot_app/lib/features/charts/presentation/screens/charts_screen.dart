import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../../common/theme/app_colors.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../../data/models/sensor_data_model.dart';

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({super.key});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  String _selectedRange = '1h';
  final List<String> _timeRanges = ['1h', '6h', '24h', '7d'];
  
  List<ChartData> _temperatureData = [];
  List<ChartData> _humidityData = [];
  List<ChartData> _gasData = [];
  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();
    _loadData();
    _startAutoUpdate();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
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
          });
        } else if (data['fulloption'] != null) {
          parsedData = SensorDataModel.fromJson(data['fulloption']);
        }

        if (mounted && parsedData != null) {
          setState(() {
            final now = DateTime.now();
            if (parsedData.temperature != null) {
              _temperatureData.add(ChartData(now, parsedData.temperature!));
              if (_temperatureData.length > 50) _temperatureData.removeAt(0);
            }
            if (parsedData.humidity != null) {
              _humidityData.add(ChartData(now, parsedData.humidity!));
              if (_humidityData.length > 50) _humidityData.removeAt(0);
            }
            if (parsedData.gas != null) {
              _gasData.add(ChartData(now, parsedData.gas!.toDouble()));
              if (_gasData.length > 50) _gasData.removeAt(0);
            }
          });
        }
      }
    } catch (e) {
      // Handle error
    }
  }

  void _startAutoUpdate() {
    _updateTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('Biểu đồ'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time range selector
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _timeRanges.map((range) {
                  final isSelected = range == _selectedRange;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedRange = range;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accentBlue
                            : AppColors.bgCard,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        range,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textMuted,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            
            // Charts
            if (_temperatureData.isNotEmpty)
              _buildChartCard(
                'Nhiệt độ',
                '°C',
                _temperatureData,
                AppColors.sensorTemperature,
                Icons.thermostat,
              ),
            if (_temperatureData.isNotEmpty) const SizedBox(height: 16),
            
            if (_humidityData.isNotEmpty)
              _buildChartCard(
                'Độ ẩm',
                '%',
                _humidityData,
                AppColors.sensorHumidity,
                Icons.water_drop,
              ),
            if (_humidityData.isNotEmpty) const SizedBox(height: 16),
            
            if (_gasData.isNotEmpty)
              _buildChartCard(
                'Khí Gas',
                'ADC',
                _gasData,
                AppColors.sensorGas,
                Icons.air,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(
    String title,
    String unit,
    List<ChartData> data,
    Color color,
    IconData icon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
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


