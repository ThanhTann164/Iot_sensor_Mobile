import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/auth_model.dart';
import '../../../../services/api/api_service.dart';
import '../../../../services/storage/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;
  final AuthModel? user;

  AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
    this.user,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
    AuthModel? user,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      user: user ?? this.user,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _apiService;

  AuthNotifier(this._apiService) : super(AuthState()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final token = await SecureStorageService.getAccessToken();
    if (token != null) {
      final userId = await SecureStorageService.getUserId();
      final username = await SecureStorageService.getUserName();
      final email = await SecureStorageService.getUserEmail();

      if (userId != null && username != null) {
        state = state.copyWith(
          isAuthenticated: true,
          user: AuthModel(
            accessToken: token,
            userId: userId,
            username: username,
            email: email,
          ),
        );
      }
    }
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiService.login(username, password);
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        // Save tokens and user data
        if (data['user'] != null) {
          final userData = data['user'];
          await SecureStorageService.saveUserId(userData['id']);
          await SecureStorageService.saveUserName(userData['username']);
          if (userData['email'] != null) {
            await SecureStorageService.saveUserEmail(userData['email']);
          }
        }

        // Create auth model (adjust based on your API response)
        final authModel = AuthModel(
          accessToken: data['token'] ?? data['access_token'] ?? 'dummy_token',
          refreshToken: data['refresh_token'],
          userId: data['user']?['id'] ?? 1,
          username: data['user']?['username'] ?? username,
          email: data['user']?['email'],
        );

        await SecureStorageService.saveAccessToken(authModel.accessToken);
        if (authModel.refreshToken != null) {
          await SecureStorageService.saveRefreshToken(authModel.refreshToken!);
        }

        state = state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          user: authModel,
        );

        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Login failed',
        );
        return false;
      }
    } catch (e) {
      appLogger.e('Login error: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> register(String username, String password, String? email) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiService.register(username, password, email);
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Auto login after registration
        return await login(username, password);
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Registration failed',
        );
        return false;
      }
    } catch (e) {
      appLogger.e('Registration error: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<void> logout() async {
    await SecureStorageService.clearAll();
    state = AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return AuthNotifier(apiService);
});


