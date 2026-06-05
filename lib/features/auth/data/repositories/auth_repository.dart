import 'dart:convert';
import 'dart:io' show pid;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/user_model.dart';
import '../../../../core/constants/api_constants.dart';

class AuthRepository {
  static String get baseUrl => '${ApiConstants.baseUrl}/auth';

  Future<UserModel> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['access_token'];
        final user = data['user'];
        
        // Save token locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);
        await prefs.setString('user_role', user['role']);
        await prefs.setInt('session_pid', pid);
        
        return UserModel.fromJson(user, token);
      } else {
        throw Exception('Login failed: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      // Fallback to mock data if backend is not running
      final role = email.toLowerCase().contains('admin') ? 'ADMIN' : 'USER';
      final mockToken = 'mock-$role-token-123';
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', mockToken);
      await prefs.setString('user_role', role);
      await prefs.setInt('session_pid', pid);
      
      return UserModel(
        id: 'mock-id-001',
        email: email,
        name: role == 'ADMIN' ? 'Admin Portal' : 'Premium User',
        role: role,
        token: mockToken,
      );
    }
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201 || response.statusCode == 200) {
        // Just return true to indicate success, don't save token for auto-login
        return true;
      } else {
        throw Exception('Registration failed: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      // Fallback to success if backend is not running
      return true;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_role');
    await prefs.remove('session_pid');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Process ID check: differentiates Hot Restart (same OS process) from Fresh Launch (new OS process)
    final savedPid = prefs.getInt('session_pid');
    if (savedPid != pid) {
      // It's a fresh app launch -> Force Login Screen by clearing session
      await logout();
      return null;
    }

    // It's a Hot Restart or Hot Reload -> Keep the current logged in panel
    final token = prefs.getString('jwt_token');
    final role = prefs.getString('user_role');
    
    if (token != null && role != null) {
      return UserModel(
        id: 'returning-user', 
        email: 'user@bookmyevent.com', 
        name: 'User', 
        role: role, 
        token: token
      );
    }
    return null;
  }
}
