import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/meeting.dart';
import '../config.dart';

class MeetingService extends ChangeNotifier {
  final String baseUrl = '${Config.baseUrl}/meetings';
  final Dio _dio = Dio();

  Future<Meeting> createMeeting(String hostUsername) async {
    try {
      final response = await _dio.post('$baseUrl/create', queryParameters: {
        'hostUsername': hostUsername,
      });
      if (response.statusCode == 200) {
        return Meeting.fromJson(response.data);
      } else {
        throw Exception('Failed to create meeting');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Meeting?> getMeeting(String roomName) async {
    try {
      final response = await _dio.get('$baseUrl/$roomName');
      if (response.statusCode == 200) {
        return Meeting.fromJson(response.data);
      } else {
        return null;
      }
    } catch (e) {
      // If 404, return null? Or rethrow?
      // For now, let's just return null on error for simplicity or rethrow if it's connection error
      print("Error getting meeting: $e");
      return null;
    }
  }
}
