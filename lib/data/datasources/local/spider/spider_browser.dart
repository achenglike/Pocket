// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:pocket/utils/constants/strings.dart';
import 'package:pocket/utils/logger.dart';

import 'spider_browser_initscripts.dart';

class SpiderBrowser {
  String url;
  late HeadlessInAppWebView _webView;
  final Completer<HtmlData> _completer = Completer<HtmlData>();
  dynamic _records = [];
  Timer? _takeInfoTimer;

  SpiderBrowser(this.url) {
    _webView = HeadlessInAppWebView(
        initialSize: const Size(1080, 1920),
        initialUserScripts: UnmodifiableListView<UserScript>([xhrRecord]),
        initialUrlRequest: URLRequest(url: Uri.parse(url)),
        initialOptions: InAppWebViewGroupOptions(
            crossPlatform: InAppWebViewOptions(
                userAgent: globalUserAgent,
                useShouldOverrideUrlLoading: true,
                mediaPlaybackRequiresUserGesture: false),
            android: AndroidInAppWebViewOptions(
              useHybridComposition: true,
            ),
            ios: IOSInAppWebViewOptions(
              allowsInlineMediaPlayback: false,
            )),
        onWebViewCreated: (controller) {
          controller.addJavaScriptHandler(handlerName: '_xhr_record', callback: (args) {
            _records = args[0];
            return true;
          });
        },
        onConsoleMessage: (controller, consoleMessage) {
          // logger.i("console: ${consoleMessage.message}");
        },
        shouldOverrideUrlLoading:
            (controller, navigationAction) async {
          var uri = navigationAction.request.url!;
          if (![
            "http",
            "https",
            "file",
            "chrome",
            "data",
            "javascript",
            "about"
          ].contains(uri.scheme)) {
            return NavigationActionPolicy.CANCEL;
          }
          return NavigationActionPolicy.ALLOW;
        },
        onLoadStart: (controller, url) async {
        },
        onLoadStop: (controller, url) async {
          _takeInfoTimer?.cancel();
          _takeInfoTimer = Timer(const Duration(seconds: 5), () async {
            _infoTake(controller, url);
          });
        },
        onLoadError: (controller, url, code, message) async {
          logger.d("onLoadError: $message");
        });
  }

  Future<void> _infoTake(InAppWebViewController controller, Uri? url) async {
    dynamic xhrRecords;
    try {
      var getXHRRecordsJS = """
             window._pocket_xhr_;
            """;
      xhrRecords = await controller.evaluateJavascript(source: getXHRRecordsJS).timeout(const Duration(seconds: 5));
      // 如果xhrRecords 是字符串类型，就decode
      if (xhrRecords is String) {
        xhrRecords = json.decode(xhrRecords);
      }
    } catch (e) {
      logger.d("xhr time out set _records");
      xhrRecords = _records;
    }
    var title = await controller.getTitle();
    var html = await controller.getHtml();
    _completer.complete(
        HtmlData(this.url, url?.toString() ?? "", title ?? "", html ?? "", xhrRecords));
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
  List<dynamic> xhr;

  HtmlData(this.url, this.redirectUrl, this.title, this.html, this.xhr);

  String str() {
    return json.encode({"url": url, "redirect_url": redirectUrl, "title": title, "html": html, "xhr": xhr});
    // return "{url: '$url', title: '$title', html: '$html'}";
  }
}
