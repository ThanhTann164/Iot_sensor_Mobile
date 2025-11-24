import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../../core/utils/logger.dart';
import '../storage/secure_storage_service.dart';

class ApiService {
  late final Dio _dio;
  String? _baseUrl;

  ApiService() {
    // Tự động detect API URL
    _baseUrl = AppConfig.apiBaseUrl;
    // Nếu là localhost, thử dùng IP thực tế cho mobile
    if (_baseUrl.contains('localhost') || _baseUrl.contains('127.0.0.1')) {
      _baseUrl = 'http://192.168.1.193:5000';
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl!,
        connectTimeout: Duration(milliseconds: AppConfig.apiTimeout),
        receiveTimeout: Duration(milliseconds: AppConfig.apiTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add token to headers
          final token = await SecureStorageService.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          appLogger.d('Request: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          appLogger.d('Response: ${response.statusCode} ${response.requestOptions.path}');
          return handler.next(response);
        },
        onError: (error, handler) async {
          // Handle 401 - Unauthorized
          if (error.response?.statusCode == 401) {
            // Try to refresh token
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Retry original request
              final opts = error.requestOptions;
              final token = await SecureStorageService.getAccessToken();
              opts.headers['Authorization'] = 'Bearer $token';
              try {
                final response = await _dio.fetch(opts);
                return handler.resolve(response);
              } catch (e) {
                return handler.next(error);
              }
            }
          }
          appLogger.e('Error: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await SecureStorageService.getRefreshToken();
      if (refreshToken == null) return false;

      // Call refresh token API
      final response = await _dio.post(
        '/api/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200) {
        final newToken = response.data['access_token'];
        await SecureStorageService.saveAccessToken(newToken);
        return true;
      }
      return false;
    } catch (e) {
      appLogger.e('Token refresh failed: $e');
      return false;
    }
  }

  // Auth APIs
  Future<Response> login(String username, String password) async {
    return await _dio.post(
      '/api/users/login',
      data: {
        'username': username,
        'password': password,
      },
    );
  }

  Future<Response> register(String username, String password, String? email) async {
    return await _dio.post(
      '/api/users/register',
      data: {
        'username': username,
        'password': password,
        'email': email,
      },
    );
  }

  // Sensor Data APIs
  Future<Response> getSensorData() async {
    return await _dio.get('/api/data');
  }

  Future<Response> getSensorDataByTimeRange(String range) async {
    return await _dio.get('/api/sensors/history', queryParameters: {'range': range});
  }

  // Device Control APIs
  Future<Response> controlDevice(String device, String state) async {
    return await _dio.post(
      '/api/device/control',
      data: {
        'device': device,
        'state': state,
      },
    );
  }

  Future<Response> getDeviceStates() async {
    return await _dio.get('/api/devices');
  }
}

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

