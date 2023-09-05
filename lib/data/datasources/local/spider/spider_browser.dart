import 'dart:async';
import 'dart:convert';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:pocket/utils/constants/strings.dart';
import 'package:pocket/utils/logger.dart';

class SpiderBrowser {
  String url;
  late HeadlessInAppWebView _webView;
  final Completer<HtmlData> _completer = Completer<HtmlData>();

  SpiderBrowser(this.url) {
    _webView = HeadlessInAppWebView(
        initialUrlRequest: URLRequest(url: Uri.parse(url)),
        initialOptions: InAppWebViewGroupOptions(crossPlatform: InAppWebViewOptions(userAgent: globalUserAgent)),
        onWebViewCreated: (controller) {},
        onConsoleMessage: (controller, consoleMessage) {
          // logger.i("console: ${consoleMessage.message}");
        },
        onLoadStart: (controller, url) async {},
        onLoadStop: (controller, url) async {
          await Future.delayed(const Duration(seconds: 2));
          var title = await controller.getTitle();
          var html = await controller.getHtml();
          _completer.complete(
              HtmlData(this.url, url?.toString() ?? "", title ?? "", html ?? ""));
        },
        onLoadError: (controller, url, code, message) async {
          logger.d("onLoadError: $message");
          _completer.completeError("$code:$message");
        });
  }

  Future<HtmlData> getData() async {
    await _webView.run();
    var data = await _completer.future;
    return data;
  }

  void destroy() {
    _webView.dispose();
  }
}

class HtmlData {
  String url;
  String redirectUrl;
  String title;
  String html;

  HtmlData(this.url, this.redirectUrl, this.title, this.html);

  String str() {
    return json.encode({"url": url, "redirect_url": redirectUrl, "title": title, "html": html});
    // return "{url: '$url', title: '$title', html: '$html'}";
  }
}

String htmlDataJson(HtmlData data) {
  return json.encode({"url": data.url, "redirect_url": data.redirectUrl, "title": data.title, "html":data.html});
}