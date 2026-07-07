import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Singleton Dio HTTP client configured for the Homie device.
class DioClient {
  DioClient._();
  static DioClient? _instance;
  static DioClient get instance => _instance ??= DioClient._();

  late Dio _dio;
  Dio get dio => _dio;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final ip = prefs.getString(AppConstants.keyDeviceIp) ?? AppConstants.defaultDeviceIp;
    final baseUrl = (ip.startsWith('http://') || ip.startsWith('https://')) ? ip : 'http://$ip';
    _dio = _createDio(baseUrl);
  }

  Dio _createDio(String baseUrl) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {'Content-Type': 'application/json'},
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    dio.interceptors.addAll([
      _JsonDecodeInterceptor(),
      _LoggingInterceptor(),
    ]);

    return dio;
  }

  /// Update the base URL (called when user changes device IP in settings).
  Future<void> updateBaseUrl(String ip) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyDeviceIp, ip);
    final baseUrl = (ip.startsWith('http://') || ip.startsWith('https://')) ? ip : 'http://$ip';
    _dio.options.baseUrl = baseUrl;
  }
}

class _JsonDecodeInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.data is String) {
      final String dataStr = (response.data as String).trim();
      if ((dataStr.startsWith('{') && dataStr.endsWith('}')) ||
          (dataStr.startsWith('[') && dataStr.endsWith(']'))) {
        try {
          response.data = jsonDecode(dataStr);
        } catch (_) {
          // Keep as string if parsing fails
        }
      }
    }
    handler.next(response);
  }
}

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // ignore: avoid_print
    print('[DioClient] → ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // ignore: avoid_print
    print('[DioClient] ← ${response.statusCode} ${response.requestOptions.path}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // ignore: avoid_print
    print('[DioClient] ✖ ${err.type}: ${err.message}');
    handler.next(err);
  }
}
