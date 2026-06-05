import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';

class AdminRepository {
  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> getAnalytics() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/events/admin/analytics'),
        headers: await _getAuthHeaders(),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load analytics: ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> getEvents() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/events'),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load events');
      }
    } catch (e) {
      return [];
    }
  }

  Future<dynamic> createEvent(Map<String, dynamic> eventData) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/events'),
      headers: await _getAuthHeaders(),
      body: jsonEncode(eventData),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create event: ${response.body}');
    }
  }

  Future<void> createTicketType(String eventId, Map<String, dynamic> ticketData) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/events/$eventId/tickets'),
      headers: await _getAuthHeaders(),
      body: jsonEncode(ticketData),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to add ticket type: ${response.body}');
    }
  }

  Future<void> deleteEvent(String eventId) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.baseUrl}/events/$eventId'),
      headers: await _getAuthHeaders(),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete event');
    }
  }
}
