// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';

import 'package:flutter_js/extensions/fetch.dart';
import 'package:flutter_js/flutter_js.dart';
import 'package:pocket/data/datasources/local/spider/spider_browser.dart';
import 'package:pocket/data/datasources/local/spider/spider_js.dart';
import 'package:pocket/data/datasources/local/spider/spider_resouce.dart';
import 'package:pocket/domain/models/spider_model.dart';
import 'package:pocket/utils/logger.dart';
import 'package:tuple/tuple.dart';

import 'spider/spider_engine.dart';

class SpiderService {

  SpiderService() {
    SpiderEngine();
  }

  Future<void> updateSpiderSource(String url) =>
      SpiderResource().updateSpiderSource(url);

  Future<String> getSpiderSource() => SpiderResource().getSpiderSource();

  Future<List<SpiderScript>> getLocalSpiderScript() =>
      SpiderResource().getLocalSpiderScript();

  Future<List<SpiderScript>> getNetSpiderScript() =>
      SpiderResource().getNetSpiderScript();

  Future<void> deleteLocalSpiderScript(SpiderScript script) {
    return SpiderResource().deleteSpiderScript(script);
  }

  Future<void> installSpiderScript(SpiderScript script) {
    return SpiderResource().saveSpiderScript(script);
  }

  Future<void> updateSpiderScript(SpiderScript script) {
    return SpiderResource().saveSpiderScript(script);
  }

  setParseResultCallback(ParseResultCall callback) {
    SpiderEngine().parseResultCall = callback;
  }

  StreamController<String?> urlParsing() {
    return SpiderEngine().spiderParsing;
  }

  void commitTaskUrl(String url) {
    SpiderEngine().process(url);
  }

  StreamController<Tuple2<List<String>, List<String>>> pendingUrlStream() {
    return SpiderEngine().pendingUrlStream();
  }

  void removeUrl(String url) {
    SpiderEngine().removeUrl(url);
  }

  void retryUrl(String url) {
    SpiderEngine().retryUrl(url);
  }

  Future<HtmlData> getUrlContent(String url) async {
    var browser = SpiderBrowser(url);
    var data = await browser.getData();
    browser.destroy();
    return data;
  }

  // run js code
  Future<String> runJSCode(String jsCode, String entry, String data) async {
    JavascriptRuntime _jsRuntime = await getEnhanceJavascriptRuntime();
    // load input js code
    _jsRuntime.evaluate(jsCode);
    // run js code with entry method and data
    logger.e("""
                ${entry.trim()}('$data');
              """);
    var asyncResult = await _jsRuntime.evaluateAsync("""
                ${entry.trim()}('$data');
              """);
    _jsRuntime.executePendingJob();
    var promiseResolved = await _jsRuntime.handlePromise(asyncResult);
    _jsRuntime.dispose();
    return promiseResolved.stringResult;
  }
}
