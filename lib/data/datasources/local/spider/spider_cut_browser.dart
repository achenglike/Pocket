// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:ui';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:pocket/utils/constants/strings.dart';
import 'package:pocket/utils/logger.dart';

class SpiderCutBrowser {
  String url;
  late HeadlessInAppWebView _webView;
  final Completer<CutData> _completer = Completer<CutData>();

  SpiderCutBrowser(this.url) {
    _webView = HeadlessInAppWebView(
        initialSize: const Size(360, 640),
        initialUrlRequest: URLRequest(url: Uri.parse(url)),
        initialOptions: InAppWebViewGroupOptions(crossPlatform: InAppWebViewOptions(userAgent: globalUserAgent, useShouldOverrideUrlLoading: true)),
        onWebViewCreated: (controller) {},
        onConsoleMessage: (controller, consoleMessage) {
          logger.i("console: ${consoleMessage.message}");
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
        onLoadStart: (controller, url) async {},
        onLoadStop: (controller, url) async {
          // use data-src replace src and set style.width = 100% !important height = auto !important
          var imgFixJs = """
            var imgs = document.getElementsByTagName('img');
            for (var i = 0; i < imgs.length; i++) {
              var img = imgs[i];
              var src = img.getAttribute('src');
              var dataSrc = img.getAttribute('data-src');
              if (!src || src === '' || src.startsWith('data:image')) {
                if (dataSrc && dataSrc !== '') {
                  img.setAttribute('src', dataSrc);
                  img.setAttribute('style', 'width: 100% !important; height: auto !important;');
                }
              }
            }
          """;
          var imgFixResult = await controller.evaluateJavascript(source: imgFixJs);

          var injectJs = await controller.injectJavascriptFileFromAsset(
              assetFilePath: "assets/js/Readability.js");
          logger.d("inject readability finish");
          var source = """
            var inheritProperties = ["font-family","font-size","font-weight","font-style","color","text-align","text-decoration","text-transform","line-height","letter-spacing","word-spacing","list-style-type","list-style-position","border-collapse","border-spacing","caption-side","visibility"];

            var each = Array.prototype.forEach;

            function computedStyleToInlineStyle(element, defaultStyle) {
              if (!element) {
                throw new Error("No element specified.");
              }

              each.call(element.children, function (child) {
                computedStyleToInlineStyle(child, defaultStyle);
              });

              var computedStyle = getComputedStyle(element);
              each.call(computedStyle, function (property) {
                var value = computedStyle.getPropertyValue(property);
                var defaultValue = defaultStyle.getPropertyValue(property);
                if (inheritProperties.indexOf(property) >= 0 || value != defaultValue) {
                  element.style[property] = value;
                }
              });
            }

            function getArticle() {
                var tempElement = document.createElement('p');
                document.body.appendChild(tempElement);
                var defaultStyle = getComputedStyle(tempElement);
                computedStyleToInlineStyle(document.body, defaultStyle)

                var article = new Readability(document).parse();
                var title = article.title;
                var content = article.content;

                // tempElement.parentNode.removeChild(tempElement);
                return {
                    title: title,
                    content: content
                };
            }
            getArticle();
          """;
          var result = await controller.evaluateJavascript(source: source);
          if (result == null) {
            _completer.completeError("cut browser get null");
            logger.d("result is null");
            return;
          }
          var title = result['title'].toString();
          if (title.isEmpty) {
            title = await controller.getTitle() ?? "";
          }
          _completer.complete(CutData(url?.toString() ?? "", title, result['content']));
        },
        onLoadError: (controller, url, code, message) async {
          logger.d("onLoadError: $message");
        });
  }

  Future<CutData> getData() async {
    await _webView.run();
    var data = await _completer.future;
    return data;
  }

  void destroy() {
    _webView.dispose();
  }
}

class CutData {
  String redirectUrl;
  String title;
  String content;

  CutData(this.redirectUrl, this.title, this.content);
}
