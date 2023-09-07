import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_js/flutter_js.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/domain/models/spider_model.dart';

import 'spider_browser.dart';

Future<JsEvalResult> parseData(SpiderScript node, String inputUrl) async {
  final JavascriptRuntime _jsRuntime = getJavascriptRuntime();
  try {
    final baseFetch =
        await rootBundle.loadString('packages/flutter_js/assets/js/fetch.js');
    final baseFetchResult = _jsRuntime.evaluate(baseFetch);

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

    final jsContent = await File(node.localPath!).readAsString();
    final revealResult = _jsRuntime.evaluate(jsContent);

    var asyncResult = await _jsRuntime.evaluateAsync("""
                ${node.entryMethod}('$inputUrl');
              """);
    _jsRuntime.executePendingJob();
    return await _jsRuntime.handlePromise(asyncResult);
  } finally {
    _jsRuntime.dispose();
  }
}
