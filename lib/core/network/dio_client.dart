import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/api_config.dart';

class DioClient {
  DioClient._();

  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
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
                      error: 'User is not logged in',
                    ),
                  );
                  return;
                }

                // Refresh the session if it expires soon.
                final expiresAt = session.expiresAt;

                if (expiresAt != null &&
                    expiresAt <=
                        DateTime.now().millisecondsSinceEpoch ~/ 1000 + 60) {
                  final refreshed = await auth.refreshSession();
                  session = refreshed.session;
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
