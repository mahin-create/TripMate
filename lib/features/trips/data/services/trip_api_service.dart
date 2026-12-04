import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';

class TripApiService {
  final Dio _dio = DioClient.dio;

  Future<List<Map<String, dynamic>>> getMyTrips() async {
    final response = await _dio.get('/api/trips/');

    final data = response.data['data'] as List;

    return data.map((trip) => Map<String, dynamic>.from(trip)).toList();
  }

  Future<Map<String, dynamic>> createTrip(Map<String, dynamic> tripData) async {
    final response = await _dio.post('/api/trips/', data: tripData);

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> generateItinerary(
    Map<String, dynamic> itineraryData,
  ) async {
    final response = await _dio.post(
      '/api/ai/generate-itinerary',
      data: itineraryData,
    );

    return Map<String, dynamic>.from(response.data);
  }
}
