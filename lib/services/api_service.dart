import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ── Change this to match your Flask server ──────────────────────────────
  static const String baseUrl = 'http://127.0.0.1:5000';

  // ── Debug logger ─────────────────────────────────────────────────────────
  static void _log(String tag, String message) {
    if (kDebugMode) {
      print('🔵 [Haraya/$tag] $message');
    }
  }

  static void _logError(String tag, String message) {
    if (kDebugMode) {
      print('🔴 [Haraya/$tag] $message');
    }
  }

  static void _logSuccess(String tag, String message) {
    if (kDebugMode) {
      print('✅ [Haraya/$tag] $message');
    }
  }

  // ── Headers ───────────────────────────────────────────────────────────────
  static Future<Map<String, String>> _getHeaders({bool isJson = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionCookie = prefs.getString('session_cookie') ?? '';
    final headers = {
      'Content-Type': isJson ? 'application/json' : 'application/x-www-form-urlencoded',
      'Accept': 'application/json',
      if (sessionCookie.isNotEmpty) 'Cookie': sessionCookie,
    };
    _log('Headers', 'Built headers: $headers');
    return headers;
  }

  static Future<void> _saveSessionCookie(http.Response response) async {
    final cookie = response.headers['set-cookie'];
    if (cookie != null) {
      final sessionPart = cookie.split(';').first;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('session_cookie', sessionPart);
      _logSuccess('Cookie', 'Session cookie saved: $sessionPart');
    } else {
      _log('Cookie', 'No set-cookie header in response.');
    }
  }

  // ── LOGIN ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final url = '$baseUrl/login';
    _log('Login', 'POST → $url');
    _log('Login', 'Payload: email=$email, password=[hidden]');

    try {
      final headers = await _getHeaders();
      final body = jsonEncode({'action': 'signin', 'email': email, 'password': password});
      _log('Login', 'Request body: $body');

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: body,
      ).timeout(const Duration(seconds: 10));

      _log('Login', 'Status code: ${response.statusCode}');
      _log('Login', 'Response headers: ${response.headers}');
      _log('Login', 'Raw body: ${response.body}');

      await _saveSessionCookie(response);

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      _logSuccess('Login', 'Decoded response: $decoded');
      return decoded;

    } on FormatException catch (e) {
      _logError('Login', 'JSON decode failed: $e');
      return {'success': false, 'message': 'Server returned unexpected response (not JSON). Check CORS / Flask.'};
    } catch (e) {
      _logError('Login', 'Exception: $e');
      rethrow;
    }
  }

  // ── SIGNUP ────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> signup({
    required String fname,
    required String lname,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final url = '$baseUrl/login';
    _log('Signup', 'POST → $url');
    _log('Signup', 'Payload: fname=$fname, lname=$lname, email=$email');

    try {
      final headers = await _getHeaders();
      final body = jsonEncode({
        'action': 'signup',
        'fname': fname,
        'lname': lname,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
      });
      _log('Signup', 'Request body: $body');

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: body,
      ).timeout(const Duration(seconds: 10));

      _log('Signup', 'Status code: ${response.statusCode}');
      _log('Signup', 'Response headers: ${response.headers}');
      _log('Signup', 'Raw body: ${response.body}');

      await _saveSessionCookie(response);

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      _logSuccess('Signup', 'Decoded response: $decoded');
      return decoded;

    } on FormatException catch (e) {
      _logError('Signup', 'JSON decode failed: $e');
      return {'success': false, 'message': 'Server returned unexpected response (not JSON). Check CORS / Flask.'};
    } catch (e) {
      _logError('Signup', 'Exception: $e');
      rethrow;
    }
  }

  // ── LOGOUT ────────────────────────────────────────────────────────────────
  static Future<void> logout() async {
    _log('Logout', 'GET → $baseUrl/logout');
    try {
      final headers = await _getHeaders(isJson: false);
      final response = await http.get(
        Uri.parse('$baseUrl/logout'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));
      _log('Logout', 'Status: ${response.statusCode}');
    } catch (e) {
      _logError('Logout', 'Exception: $e');
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('session_cookie');
      await prefs.remove('user_data');
      _logSuccess('Logout', 'Local session cleared.');
    }
  }

  // ── SELLER APPLICATION ────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> submitSellerApplication({
    required String storeName,
    required String ownerName,
    required String phone,
    required String email,
    required String region,
    required String province,
    required String city,
    required String barangay,
    required String exactAddress,
    required String zipCode,
    required String productCategory,
    required String validIdPath,
    required String documentPath,
  }) async {
    final url = '$baseUrl/apply';
    _log('SellerApply', 'POST (multipart) → $url');

    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionCookie = prefs.getString('session_cookie') ?? '';

      final request = http.MultipartRequest('POST', Uri.parse(url));
      if (sessionCookie.isNotEmpty) request.headers['Cookie'] = sessionCookie;
      request.headers['Accept'] = 'application/json';

      request.fields.addAll({
        'store_name': storeName,
        'owner_name': ownerName,
        'phone': phone,
        'email': email,
        'region': region,
        'province': province,
        'city': city,
        'barangay': barangay,
        'exact_address': exactAddress,
        'zip_code': zipCode,
        'product_category': productCategory,
      });
      _log('SellerApply', 'Fields: ${request.fields}');

      if (validIdPath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath('valid_id', validIdPath));
        _log('SellerApply', 'Attached valid_id: $validIdPath');
      }
      if (documentPath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath('document', documentPath));
        _log('SellerApply', 'Attached document: $documentPath');
      }

      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);

      _log('SellerApply', 'Status: ${response.statusCode}');
      _log('SellerApply', 'Raw body: ${response.body}');

      await _saveSessionCookie(response);

      try {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        _logSuccess('SellerApply', 'Decoded: $decoded');
        return decoded;
      } catch (_) {
        if (response.statusCode == 302 || response.statusCode == 200) {
          _logSuccess('SellerApply', 'Redirect/200 treated as success.');
          return {'success': true, 'message': 'Application submitted successfully!'};
        }
        return {'success': false, 'message': 'Unexpected server response (${response.statusCode}).'};
      }
    } catch (e) {
      _logError('SellerApply', 'Exception: $e');
      rethrow;
    }
  }

  // ── RIDER APPLICATION ─────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> submitRiderApplication({
    required String firstName,
    required String lastName,
    required String birthday,
    required String age,
    required String gender,
    required String contactNumber,
    required String email,
    required String region,
    required String province,
    required String city,
    required String barangay,
    required String exactAddress,
    required String zipCode,
    required String vehicleType,
    required String vehicleModel,
    required String plateNumber,
    required String vehicleFrontPath,
    required String vehicleBackPath,
    required String validIdPath,
    required String licensePath,
    required String orcrPath,
  }) async {
    final url = '$baseUrl/RiderApply';
    _log('RiderApply', 'POST (multipart) → $url');

    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionCookie = prefs.getString('session_cookie') ?? '';

      final request = http.MultipartRequest('POST', Uri.parse(url));
      if (sessionCookie.isNotEmpty) request.headers['Cookie'] = sessionCookie;
      request.headers['Accept'] = 'application/json';

      request.fields.addAll({
        'first_name': firstName,
        'last_name': lastName,
        'birthday': birthday,
        'age': age,
        'gender': gender,
        'contact_number': contactNumber,
        'email': email,
        'region': region,
        'province': province,
        'city': city,
        'barangay': barangay,
        'exact_address': exactAddress,
        'zip_code': zipCode,
        'vehicle_type': vehicleType,
        'vehicle_model': vehicleModel,
        'plate_number': plateNumber,
      });
      _log('RiderApply', 'Fields: ${request.fields}');

      Future<void> attachFile(String path, String field) async {
        if (path.isNotEmpty) {
          request.files.add(await http.MultipartFile.fromPath(field, path));
          _log('RiderApply', 'Attached $field: $path');
        }
      }

      await attachFile(vehicleFrontPath, 'vehicle_front');
      await attachFile(vehicleBackPath, 'vehicle_back');
      await attachFile(validIdPath, 'valid_id');
      await attachFile(licensePath, 'license');
      await attachFile(orcrPath, 'orcr');

      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);

      _log('RiderApply', 'Status: ${response.statusCode}');
      _log('RiderApply', 'Raw body: ${response.body}');

      await _saveSessionCookie(response);

      try {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        _logSuccess('RiderApply', 'Decoded: $decoded');
        return decoded;
      } catch (_) {
        if (response.statusCode == 302 || response.statusCode == 200) {
          _logSuccess('RiderApply', 'Redirect/200 treated as success.');
          return {'success': true, 'message': 'Rider application submitted successfully!'};
        }
        return {'success': false, 'message': 'Unexpected server response (${response.statusCode}).'};
      }
    } catch (e) {
      _logError('RiderApply', 'Exception: $e');
      rethrow;
    }
  }
}
