import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../models/itinerary_model.dart';

class ItineraryApiService {
  final Dio _dio = DioClient.dio;

  Future<ItineraryModel> generateItinerary(
    Map<String, dynamic> tripData,
  ) async {
    final response = await _dio.post(
      '/api/ai/generate-itinerary',
      data: tripData,
    );

    return ItineraryModel.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<ItineraryDay> regenerateDay(Map<String, dynamic> dayData) async {
    final response = await _dio.post('/api/ai/regenerate-day', data: dayData);

    return ItineraryDay.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<ItineraryActivity> regenerateActivity(
    Map<String, dynamic> activityData,
  ) async {
    final response = await _dio.post(
      '/api/ai/regenerate-activity',
      data: activityData,
    );

    return ItineraryActivity.fromJson(Map<String, dynamic>.from(response.data));
  }
}
