import 'dart:io';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';

class DioServices {
  static final _dio = Dio(
    BaseOptions(
      validateStatus: (_) => true,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(minutes: 2),
      receiveTimeout: const Duration(minutes: 2),
    ),
  );
  static final _logger = Logger();

  static void Function()? onUnauthorized;

  static (bool, String) _dioExceptionHandle(DioExceptionType exception) {
    switch (exception) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return (true, 'Request timed out. Please try again later.');
      case DioExceptionType.badCertificate:
        return (false, 'Bad certificate. Please try again later.');
      case DioExceptionType.badResponse:
        return (false, 'Bad response from server. Please try again later.');
      case DioExceptionType.cancel:
        return (false, 'Request was cancelled. Please try again later.');
      case DioExceptionType.connectionError:
        return (
          true,
          'Connection error. Please check your internet connection'
              ' and try again.',
        );
      case DioExceptionType.unknown:
        return (false, 'Something went wrong. Please try again later.');
    }
  }

  static (int, Map<String, dynamic>) _handleResponse(
    String url,
    Response<dynamic> response,
  ) {
    final statusCode = response.statusCode ?? 0;
    if (statusCode >= 400) {
      _logger.e(
        'Url: $url\n'
        'Status: $statusCode\n'
        'Response: ${response.data}',
      );
    }
    if (statusCode == 401 && TokensManagement.isLoggedIn) {
      onUnauthorized?.call();
    }
    final data = response.data;
    return (
      statusCode,
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  static Options get _options => Options(
    headers: TokensManagement.headers,
    responseType: ResponseType.json,
  );

  static Future<(int, Map<String, dynamic>)> getApi({
    required String url,
    int retries = 2,
  }) async {
    try {
      final response = await _dio.get<dynamic>(url, options: _options);
      return _handleResponse(url, response);
    } on DioException catch (e) {
      final dioExceptionHandle = _dioExceptionHandle(e.type);
      final dioExceptionMessage = dioExceptionHandle.$2;
      if (dioExceptionHandle.$1 && retries > 0) {
        await Future.delayed(Duration(seconds: 2 * (3 - retries)), () {});
        return getApi(url: url, retries: retries - 1);
      }
      _logger.e(
        'Url: $url\n'
        'Error: $dioExceptionMessage',
      );
      return (0, {'message': dioExceptionMessage});
    } catch (e, stackTrace) {
      _logger.e(
        'Url: $url\n'
        'Unexpected Error: $e',
        error: e,
        stackTrace: stackTrace,
      );
      return (0, {'message': 'Something went wrong. Please try again later.'});
    }
  }

  static Future<(int, Map<String, dynamic>)> postApi({
    required String url,
    required Map<String, dynamic> body,
    List<MapEntry<String, File>>? files,
    int retries = 2,
  }) async {
    try {
      final formData = FormData.fromMap({...body});
      if (files != null) {
        for (final entry in files) {
          formData.files.add(
            MapEntry(entry.key, await MultipartFile.fromFile(entry.value.path)),
          );
        }
      }
      final response = await _dio.post<dynamic>(
        url,
        data: formData,
        options: _options,
      );
      return _handleResponse(url, response);
    } on DioException catch (e) {
      final dioExceptionHandle = _dioExceptionHandle(e.type);
      final dioExceptionMessage = dioExceptionHandle.$2;
      if (dioExceptionHandle.$1 && retries > 0) {
        await Future.delayed(Duration(seconds: 2 * (3 - retries)), () {});
        return postApi(
          url: url,
          body: body,
          files: files,
          retries: retries - 1,
        );
      }
      _logger.e(
        'Url: $url\n'
        'Error: $dioExceptionMessage',
      );
      return (0, {'message': dioExceptionMessage});
    } catch (e, stackTrace) {
      _logger.e(
        'Url: $url\n'
        'Unexpected Error: $e',
        error: e,
        stackTrace: stackTrace,
      );
      return (0, {'message': 'Something went wrong. Please try again later.'});
    }
  }

  static Future<(int, Map<String, dynamic>)> postJsonApi({
    required String url,
    Map<String, dynamic> body = const {},
    int retries = 2,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        url,
        data: body,
        options: _options.copyWith(contentType: Headers.jsonContentType),
      );
      return _handleResponse(url, response);
    } on DioException catch (e) {
      final dioExceptionHandle = _dioExceptionHandle(e.type);
      final dioExceptionMessage = dioExceptionHandle.$2;
      if (dioExceptionHandle.$1 && retries > 0) {
        await Future.delayed(Duration(seconds: 2 * (3 - retries)), () {});
        return postJsonApi(url: url, body: body, retries: retries - 1);
      }
      _logger.e(
        'Url: $url\n'
        'Error: $dioExceptionMessage',
      );
      return (0, {'message': dioExceptionMessage});
    } catch (e, stackTrace) {
      _logger.e(
        'Url: $url\n'
        'Unexpected Error: $e',
        error: e,
        stackTrace: stackTrace,
      );
      return (0, {'message': 'Something went wrong. Please try again later.'});
    }
  }

  static Future<(int, Map<String, dynamic>)> putJsonApi({
    required String url,
    Map<String, dynamic> body = const {},
    int retries = 2,
  }) async {
    try {
      final response = await _dio.put<dynamic>(
        url,
        data: body,
        options: _options.copyWith(contentType: Headers.jsonContentType),
      );
      return _handleResponse(url, response);
    } on DioException catch (e) {
      final dioExceptionHandle = _dioExceptionHandle(e.type);
      final dioExceptionMessage = dioExceptionHandle.$2;
      if (dioExceptionHandle.$1 && retries > 0) {
        await Future.delayed(Duration(seconds: 2 * (3 - retries)), () {});
        return putJsonApi(url: url, body: body, retries: retries - 1);
      }
      _logger.e(
        'Url: $url\n'
        'Error: $dioExceptionMessage',
      );
      return (0, {'message': dioExceptionMessage});
    } catch (e, stackTrace) {
      _logger.e(
        'Url: $url\n'
        'Unexpected Error: $e',
        error: e,
        stackTrace: stackTrace,
      );
      return (0, {'message': 'Something went wrong. Please try again later.'});
    }
  }

  static Future<(int, Map<String, dynamic>)> deleteJsonApi({
    required String url,
    Map<String, dynamic> body = const {},
    int retries = 2,
  }) async {
    try {
      final response = await _dio.delete<dynamic>(
        url,
        data: body,
        options: _options.copyWith(contentType: Headers.jsonContentType),
      );
      return _handleResponse(url, response);
    } on DioException catch (e) {
      final dioExceptionHandle = _dioExceptionHandle(e.type);
      final dioExceptionMessage = dioExceptionHandle.$2;
      if (dioExceptionHandle.$1 && retries > 0) {
        await Future.delayed(Duration(seconds: 2 * (3 - retries)), () {});
        return deleteJsonApi(url: url, body: body, retries: retries - 1);
      }
      _logger.e(
        'Url: $url\n'
        'Error: $dioExceptionMessage',
      );
      return (0, {'message': dioExceptionMessage});
    } catch (e, stackTrace) {
      _logger.e(
        'Url: $url\n'
        'Unexpected Error: $e',
        error: e,
        stackTrace: stackTrace,
      );
      return (0, {'message': 'Something went wrong. Please try again later.'});
    }
  }

  static bool isSuccess(int statusCode) =>
      statusCode >= 200 && statusCode < 300;

  static String errorMessage(Map<String, dynamic> body) {
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final firstError = errors.values.first;
      if (firstError is List && firstError.isNotEmpty) {
        return '${firstError.first}';
      }
    }
    final message = body['message'];
    if (message is String && message.isNotEmpty) {
      return message;
    }
    return 'Something went wrong. Please try again later.';
  }
}
