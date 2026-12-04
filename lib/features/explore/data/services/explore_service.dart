import 'package:dio/dio.dart';
import 'package:tripmate/features/explore/data/models/explore_destination.dart';

import '../../../../core/network/dio_client.dart';

class ExploreService {
  Future<List<ExploreDestination>> searchDestinations(String prompt) async {
    try {
      final response = await DioClient.dio.post(
        '/api/explore/search',
        data: {'prompt': prompt},
      );

      final data = response.data as Map<String, dynamic>;

      final destinations = data['destinations'] as List<dynamic>;

      return destinations
          .map(
            (item) => ExploreDestination.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      final message = e.response?.data;

      throw Exception(
        message is Map
            ? message['detail'] ?? 'Unable to explore destinations'
            : 'Unable to connect to Explore API',
      );
    }
  }
}
