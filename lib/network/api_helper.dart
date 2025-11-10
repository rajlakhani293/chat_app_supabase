import 'dart:io';
import 'package:chat_app/domain/app_routes.dart';
import 'package:chat_app/helper/AppPreference.dart';
import 'package:chat_app/model/response/general_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../helper/log_util.dart';
import '../main.dart';
import 'error_callback.dart';

class ApiHelper {
  final Dio _dio;
  ApiHelper._internal(this._dio);

  factory ApiHelper({String baseUrl = 'https://ncbdozupvewstbjlmhar.supabase.com'}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    // Set up interceptors
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = AppPreference().getAuthToken.trim();
          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );

    // final token = AppPreference().getAuthToken.trim();
    // LogUtil().log("TOKEN: Bearer $token");
    // LogUtil().log("TOKEN: USER ID ${AppPreference().getUser()?.id}");

    // Add Alice adapter
    // if (kDebugMode) {
    // final aliceAdapter = AliceDioAdapter();
    // alice.addAdapter(aliceAdapter);
    // dio.interceptors.add(aliceAdapter);
    // dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
    // }

    // Add logger

    return ApiHelper._internal(dio);
  }

  Future<Response> get(
      String path, {
        Map<String, dynamic>? queryParameters,
      }) async {
    return _request(() => _dio.get(path, queryParameters: queryParameters));
  }

  Future<Response> post(String path, {dynamic data}) async {
    return _request(() => _dio.post(path, data: data));
  }

  Future<Response> put(String path, {dynamic data}) async {
    return _request(() => _dio.put(path, data: data));
  }

  Future<Response> delete(String path, {dynamic data}) async {
    return _request(() => _dio.delete(path, data: data));
  }

  Future<Response> uploadFile({
    required String path,
    required File file,
    String fileField = 'file',
    Map<String, dynamic>? data,
  }) async {
    final fileName = file.path.split('/').last;
    final formData = FormData.fromMap({
      fileField: await MultipartFile.fromFile(file.path, filename: fileName),
      if (data != null) ...data,
    });

    return _request(() => _dio.post(path, data: formData));
  }

  Future<Response> _request(Future<Response> Function() call) async {
    try {
      final response = await call();
      return await _handleResponse(response);
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  Future<Response> _handleResponse(Response response) async {
    final statusCode = response.statusCode ?? 0;

    LogUtil().log('_handleResponse: $statusCode');
    if (statusCode >= 200 && statusCode < 300) {
      return response;
    }

    if (statusCode == 401) {
      AppPreference().clearAll();
      final errorResponse = GeneralResponse.fromJson(response.data);
      // AppWidgets.showToastMessage(errorResponse.message ?? 'Unauthorized');

      final context = navigatorKey.currentContext;
      if (context != null) {
        // todo change to signup screen
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.splash_page,
              (route) => false,
        );
      }
      return response;
    }

    final errorResponse = GeneralResponse.fromJson(response.data);
    throw ApiException(errorResponse.message ?? "Unknown error");
  }

  Response _handleError(DioException e) {
    if (kDebugMode) {
      LogUtil().log('Dio error: ${e.message}');
    }
    return Response(
      requestOptions: e.requestOptions,
      statusCode: e.response?.statusCode,
      statusMessage: e.response?.statusMessage ?? e.message,
      data: e.response?.data ?? {'error': e.message},
    );
  }
}
