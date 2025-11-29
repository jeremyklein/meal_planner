import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';

class AuthService {
  static final AuthService instance = AuthService._init();
  AuthService._init();

  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: ApiConfig.connectTimeout,
    receiveTimeout: ApiConfig.receiveTimeout,
    sendTimeout: ApiConfig.sendTimeout,
  ));

  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _usernameKey = 'username';

  String? _token;
  int? _userId;
  String? _username;

  bool get isAuthenticated => _token != null;
  String? get token => _token;
  int? get userId => _userId;
  String? get username => _username;

  // Initialize and load saved credentials
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    _userId = prefs.getInt(_userIdKey);
    _username = prefs.getString(_usernameKey);
  }

  // Register new user
  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    String? email,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.registerEndpoint,
        data: {
          'username': username,
          'password': password,
          if (email != null) 'email': email,
        },
      );

      if (response.statusCode == 201) {
        final userId = response.data['user']['id'];
        await _saveAuthData(
          token: response.data['token'],
          userId: userId is int ? userId : int.parse(userId.toString()),
          username: response.data['user']['username'],
        );
        return {'success': true, 'message': 'Registration successful'};
      }

      return {'success': false, 'message': 'Registration failed'};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Registration failed',
      };
    }
  }

  // Login
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.loginEndpoint,
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final userId = response.data['user']['id'];
        await _saveAuthData(
          token: response.data['token'],
          userId: userId is int ? userId : int.parse(userId.toString()),
          username: response.data['user']['username'],
        );
        return {'success': true, 'message': 'Login successful'};
      }

      return {'success': false, 'message': 'Login failed'};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Login failed',
      };
    }
  }

  // Logout
  Future<void> logout() async {
    _token = null;
    _userId = null;
    _username = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_usernameKey);
  }

  // Save auth data
  Future<void> _saveAuthData({
    required String token,
    required int userId,
    required String username,
  }) async {
    _token = token;
    _userId = userId;
    _username = username;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setInt(_userIdKey, userId);
    await prefs.setString(_usernameKey, username);
  }

  // Get authorization header
  Map<String, String> getAuthHeaders() {
    if (_token == null) {
      return {};
    }
    return {'Authorization': 'Token $_token'};
  }
}
