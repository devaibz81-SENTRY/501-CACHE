import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/cache_model.dart';
import '../models/checkin_model.dart';
import '../models/server_model.dart';
import '../models/user_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final _client = http.Client();
  String? _authToken;

  String? get token => _authToken;
  void setToken(String? token) => _authToken = token;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_authToken != null) 'Authorization': 'Bearer $_authToken',
  };

  // ── Auth ────────────────────────────────────────────────────────────────────

  Future<UserModel> register(String username, String password) async {
    final res = await _client
        .post(Uri.parse('$kApiBaseUrl/auth/register'),
          headers: _headers,
          body: jsonEncode({'username': username, 'password': password}))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 201) {
      final data = jsonDecode(res.body);
      _authToken = data['token'] as String?;
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    }
    if (res.statusCode == 409) throw Exception('Username taken');
    throw Exception('Registration failed: ${res.statusCode}');
  }

  Future<UserModel> login(String username, String password) async {
    final res = await _client
        .post(Uri.parse('$kApiBaseUrl/auth/login'),
          headers: _headers,
          body: jsonEncode({'username': username, 'password': password}))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      _authToken = data['token'] as String?;
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    }
    if (res.statusCode == 401) throw Exception('Wrong password');
    if (res.statusCode == 404) throw Exception('User not found');
    throw Exception('Login failed: ${res.statusCode}');
  }

  // ── Caches ─────────────────────────────────────────────────────────────────

  Future<List<CacheModel>> getCaches({String? serverId}) async {
    try {
      final uri = serverId != null
          ? Uri.parse('$kApiBaseUrl/servers/$serverId/caches')
          : Uri.parse('$kApiBaseUrl/caches');
      final res = await _client.get(uri, headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body) as List;
        return data.map((j) => CacheModel.fromJson(j as Map<String, dynamic>)).toList();
      }
      throw Exception('Failed to load caches: ${res.statusCode}');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<CacheModel> dropCache({
    required String username,
    required double lat, required double lng,
    required String message, required String emoji,
    String? photo, String? serverId,
  }) async {
    final res = await _client
        .post(Uri.parse('$kApiBaseUrl/caches'),
          headers: _headers,
          body: jsonEncode({
            'username': username, 'lat': lat, 'lng': lng,
            'message': message, 'emoji': emoji,
            if (photo != null) 'photo': photo,
            if (serverId != null) 'serverId': serverId,
          }))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 200 || res.statusCode == 201) {
      return CacheModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to drop cache: ${res.statusCode}');
  }

  // ── Check-ins ──────────────────────────────────────────────────────────────

  Future<List<CheckInModel>> getCheckIns(String cacheId) async {
    final res = await _client
        .get(Uri.parse('$kApiBaseUrl/checkins/$cacheId'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body) as List;
      return data.map((j) => CheckInModel.fromJson(j as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load check-ins: ${res.statusCode}');
  }

  Future<void> checkIn({required String cacheId, required String username, required String note}) async {
    final res = await _client
        .post(Uri.parse('$kApiBaseUrl/checkins'),
          headers: _headers,
          body: jsonEncode({'cacheId': cacheId, 'username': username, 'note': note}))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Check-in failed: ${res.statusCode}');
    }
  }

  // ── User stats ─────────────────────────────────────────────────────────────

  Future<Map<String, int>> getUserStats(String username) async {
    final res = await _client
        .get(Uri.parse('$kApiBaseUrl/users/$username/stats'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return {
        'dropped': (data['dropped'] as num?)?.toInt() ?? 0,
        'found':   (data['found'] as num?)?.toInt() ?? 0,
      };
    }
    return {'dropped': 0, 'found': 0};
  }

  // ── Servers ────────────────────────────────────────────────────────────────

  Future<List<ServerModel>> getUserServers(String username) async {
    try {
      final res = await _client
          .get(Uri.parse('$kApiBaseUrl/users/$username/servers'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body) as List;
        return data.map((j) => ServerModel.fromJson(j as Map<String, dynamic>)).toList();
      }
      throw Exception('Failed to load servers: ${res.statusCode}');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<ServerModel> createServer({required String name, required String password, required String creatorUsername}) async {
    final res = await _client
        .post(Uri.parse('$kApiBaseUrl/servers'),
          headers: _headers,
          body: jsonEncode({'name': name, 'password': password, 'creatorUsername': creatorUsername}))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 201) {
      return ServerModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create server: ${res.statusCode}');
  }

  Future<ServerModel> joinServer({required String serverId, required String password, required String username}) async {
    final res = await _client
        .post(Uri.parse('$kApiBaseUrl/servers/join'),
          headers: _headers,
          body: jsonEncode({'serverId': serverId, 'password': password, 'username': username}))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) return ServerModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    if (res.statusCode == 403) throw Exception('Wrong password');
    if (res.statusCode == 404) throw Exception('Server not found');
    throw Exception('Failed to join server: ${res.statusCode}');
  }

  Future<ServerModel> getServer(String serverId) async {
    final res = await _client
        .get(Uri.parse('$kApiBaseUrl/servers/$serverId'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) return ServerModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    throw Exception('Server not found');
  }

  Future<List<CacheModel>> getCachesForServer(String serverId) async {
    return getCaches(serverId: serverId);
  }

  // ── Terms of Service ─────────────────────────────────────────────────────────

  Future<void> acceptTerms(String username, String termsVersion) async {
    final res = await _client
        .post(Uri.parse('$kApiBaseUrl/terms/accept'),
          headers: _headers,
          body: jsonEncode({'username': username, 'termsVersion': termsVersion}))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Failed to accept terms: ${res.statusCode}');
    }
  }

  Future<bool> hasAcceptedTerms(String username, String termsVersion) async {
    try {
      final res = await _client
          .post(Uri.parse('$kApiBaseUrl/terms/hasAccepted'),
            headers: _headers,
            body: jsonEncode({'username': username, 'termsVersion': termsVersion}))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return data['accepted'] == true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}

const String kCurrentTermsVersion = '1.0';
