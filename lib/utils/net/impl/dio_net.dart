// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dio/dio.dart' as dio_net;
import 'package:dio/dio.dart';
import 'package:pocket/utils/logger.dart';

import '../core/net.dart';
import '../core/net_error.dart';

class DioHttpClient implements HttpClient {
  final dio_net.Dio _dio = dio_net.Dio();

  DioHttpClient() {
    _dio.interceptors.add(LogInterceptor());
    _dio.options
      ..sendTimeout =  const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 10);
  }

  @override
  Future<T> call<T>(Request request, Convert<T> convert) async {
    return _call(request, convert, 0);
  }

  Future<T> _call<T>(
      Request request, Convert<T> convert, int timeErrorRetryCount) async {
    var options = dio_net.Options(headers: request.header ?? {});
    dio_net.Response response;
    try {
      response = await _dio.request(request.url(),
          data: request.params,
          options: checkOptions(
              request.method.toShortString().toUpperCase(), options));
    } on dio_net.DioError catch (e) {
      logger.e(e);
      throw NetErrorException(data: e);
    }

    if (response.statusCode == HttpStatus.ok) {
      try {
        return convert.call(response.data);
      } on Exception catch (e) {
        logger.e(e);
        logger.e(response.data);
        throw DataErrorException(data: e);
      }
    } else {
      throw NetErrorException(
          message: "http error code:${response.statusCode}",
          data: response.data);
    }
  }

  dio_net.Options checkOptions(String method, dio_net.Options? options) {
    options ??= dio_net.Options();
    options.method = method;
    return options;
  }
}
