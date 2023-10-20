// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'core/net.dart';
import 'impl/dio_net.dart';

class NetClient {
  late HttpClient _httpClient;

  NetClient._internal() {
    _httpClient = DioHttpClient();
  }

  Future<T> post<T>(String url, Convert<T> convert,
          {Map<String, String>? params, Map<String, String>? header}) =>
      _httpClient.call(
          Request.post(url, params: params, header: header), convert);

  Future<T> get<T>(String url, Convert<T> convert,
          {Map<String, String>? params, Map<String, String>? header}) =>
      _httpClient.call(
          Request.get(url, params: params, header: header), convert);

  Future<T> call<T>(Request request, Convert<T> convert) =>
      _httpClient.call(request, convert);

  static final NetClient _instance = NetClient._internal();

  factory NetClient() {
    return _instance;
  }
}
