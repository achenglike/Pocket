import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:pocket/utils/constants/strings.dart';
import 'package:pocket/utils/logger.dart';

import 'spider_browser_initscripts.dart';

class SpiderBrowser {
  String url;
  late HeadlessInAppWebView _webView;
  final Completer<HtmlData> _completer = Completer<HtmlData>();

  SpiderBrowser(this.url) {
    _webView = HeadlessInAppWebView(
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
              allowsInlineMediaPlayback: true,
            )),
        onWebViewCreated: (controller) {},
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
          await Future.delayed(const Duration(seconds: 5));
          var getXHRRecordsJS = """
             window._pocket_xhr_;
          """;
          var xhrRecords = await controller.evaluateJavascript(source: getXHRRecordsJS);
          var title = await controller.getTitle();
          var html = await controller.getHtml();
          // var cookies = await CookieManager.instance().getCookies(url: url ?? Uri.parse(this.url));
          // var cookiesStr = cookies.map((e) => "${e.name}=${e.value}").toList().join(";");
          _completer.complete(
              HtmlData(this.url, url?.toString() ?? "", title ?? "", html ?? "", xhrRecords));
        },
        onLoadError: (controller, url, code, message) async {
          logger.d("onLoadError: $message");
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
  List<dynamic> xhr;

  HtmlData(this.url, this.redirectUrl, this.title, this.html, this.xhr);

  String str() {
    return json.encode({"url": url, "redirect_url": redirectUrl, "title": title, "html": html, "xhr": xhr});
    // return "{url: '$url', title: '$title', html: '$html'}";
  }
}
