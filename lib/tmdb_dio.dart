import 'package:dio/dio.dart';

class TmdbDio {
  static const String _baseUrl = "https://api.themoviedb.org/3";

  static Dio createDio(String bearerToken) {
    final dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        headers: {
          "Authorization": "Bearer $bearerToken",
          "accept": "application/json",
        },
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );

    // 🔍 Logging (great for debugging)
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));

    return dio;
  }
}
