import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_js/flutter_js.dart';
import 'package:pocket/domain/models/spider_model.dart';

Future<JsEvalResult> parseData(SpiderScript node, String htmlData) async {
  final JavascriptRuntime _jsRuntime = getJavascriptRuntime();
  try {
    final baseFetch =
        await rootBundle.loadString('packages/flutter_js/assets/js/fetch.js');
    final baseFetchResult = _jsRuntime.evaluate(baseFetch);

    final jsContent = await File(node.localPath!).readAsString();
    final revealResult = _jsRuntime.evaluate(jsContent);

    var asyncResult = await _jsRuntime.evaluateAsync("""
                ${node.entryMethod}($htmlData);
              """);
    _jsRuntime.executePendingJob();
    return await _jsRuntime.handlePromise(asyncResult);
  } finally {
    _jsRuntime.dispose();
  }
}
