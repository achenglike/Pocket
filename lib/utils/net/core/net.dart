// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

typedef Convert<T> = T Function(dynamic data);

class Request {
  Method method;
  String _url;
  Map<String, String>? params;
  Map<String, String>? header;

  Request(this.method, this._url, {this.params, this.header});

  Request.post(String url,
      {Map<String, String>? params, Map<String, String>? header})
      : this(Method.post, url, params: params, header: header);

  Request.get(String url,
      {Map<String, String>? params, Map<String, String>? header})
      : this(Method.get, url, params: params, header: header);

  String url() => _url;
}

class Response {
  late String? data;
  late Request? request;
  late int? statusCode;
  late String? statusMessage;

  Response({
    this.data,
    this.request,
    this.statusCode,
    this.statusMessage,
  });
}

enum Method { post, get }

extension ParseToString on Method {
  String toShortString() {
    return toString().split('.').last;
  }
}

/// 网络请求接口定义
abstract class HttpClient  {

  Future<T> call<T>(Request request, Convert<T> convert);
}

abstract class HttpClientBuilder {
  final Map<String, dynamic> _header = {};
  final Map<String, dynamic> _param = {};

  HttpClientBuilder addHeader(String key, dynamic value) {
    _header[key] = value;
    return this;
  }

  HttpClientBuilder addParam(String key, dynamic value) {
    _param[key] = value;
    return this;
  }

  HttpClient build();
}
