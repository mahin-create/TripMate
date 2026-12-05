import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/api_config.dart';

class DioClient {
  DioClient._();

  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,

            // Allow Render time to wake up
            connectTimeout: const Duration(seconds: 90),

            // Allow Gemini to generate the itinerary
            receiveTimeout: const Duration(seconds: 180),

            sendTimeout: const Duration(seconds: 60),

            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              try {
                final auth = Supabase.instance.client.auth;
                var session = auth.currentSession;

                if (session == null) {
                  handler.reject(
                    DioException(
                      requestOptions: options,
                      error: 'No active session. Please log in.',
                    ),
                  );
                  return;
                }

                final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

                final expiresAt = session.expiresAt;

                if (expiresAt == null || expiresAt <= now + 60) {
                  final refreshResponse = await auth.refreshSession();
                  session = refreshResponse.session;
                }

                if (session == null) {
                  handler.reject(
                    DioException(
                      requestOptions: options,
                      error: 'Session expired. Please log in again.',
                    ),
                  );
                  return;
                }

                options.headers['Authorization'] =
                    'Bearer ${session.accessToken}';

                handler.next(options);
              } catch (e) {
                handler.reject(DioException(requestOptions: options, error: e));
              }
            },
          ),
        );
}
