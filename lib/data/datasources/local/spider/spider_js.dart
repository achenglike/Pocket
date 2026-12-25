// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:flutter_js/extensions/fetch.dart';
import 'package:flutter_js/extensions/xhr.dart';
import 'package:flutter_js/flutter_js.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/domain/models/spider_model.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:pocket/utils/logger.dart';
import 'spider_browser.dart';

Future<JavascriptRuntime> getEnhanceJavascriptRuntime() async {
  final JavascriptRuntime _jsRuntime = getJavascriptRuntime();
  xhrSetHttpClient(InterceptedClient.build(interceptors: [LoggingInterceptor()]));
  await _jsRuntime.enableFetch();

  _jsRuntime.onMessage("browserHtml", (url) async {
    var browser = SpiderBrowser(url);
    var data = await browser.getData();
    browser.destroy();
    var result = data.str();
    return result;
  });
  _jsRuntime.onMessage("toast", (message) async {
    showToast(message);
  });
  return _jsRuntime;
}

Future<JsEvalResult> parseData(SpiderScript node, String inputUrl) async {
  final JavascriptRuntime _jsRuntime = await getEnhanceJavascriptRuntime();
  try {
    final jsContent = await File(node.localPath!).readAsString();
    _jsRuntime.evaluate(jsContent);

    var asyncResult = await _jsRuntime.evaluateAsync("""
                ${node.entryMethod}('$inputUrl');
              """);
    _jsRuntime.executePendingJob();
    return await _jsRuntime.handlePromise(asyncResult);
  } finally {
    _jsRuntime.dispose();
  }
}


class LoggingInterceptor implements InterceptorContract {
  @override
  Future<RequestData> interceptRequest({required RequestData data}) async {
    logger.e('Request Start:');
    logger.e('URL: ${data.url}');
    logger.e('Method: ${data.method}');
    logger.e('Headers: ${data.headers}');
    logger.e('Body: ${data.body}');
    return data;
  }

  @override
  Future<ResponseData> interceptResponse({required ResponseData data}) async {
    logger.e('Request End:');
    logger.e('Status code: ${data.statusCode}');
    logger.e('Headers: ${data.headers}');
    logger.e('Body: ${data.body}');
    return data;
  }
}