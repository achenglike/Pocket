// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

var xhrRecord = UserScript(source: """
    (function () {
  window._pocket_xhr_ = [];
  var _XMLHttpRequest = window.XMLHttpRequest;

  window.XMLHttpRequest = function () {
    var xhr = new _XMLHttpRequest();
    var requestDetails = {
      url: null,
      method: null,
      requestHeaders: null,
      requestBody: null,
      responseHeaders: null,
      responseBody: null,
    };

    // Save the original open method
    var originalOpen = xhr.open;

    // Override the open method
    xhr.open = function (method, url) {
      requestDetails.url = url;
      requestDetails.method = method;
      originalOpen.apply(xhr, arguments);
    };

    // Override the setRequestHeader method
    xhr.setRequestHeader = function (header, value) {
      if (!requestDetails.requestHeaders) {
        requestDetails.requestHeaders = {};
      }
      requestDetails.requestHeaders[header] = value;
      xhr.__proto__.setRequestHeader.apply(xhr, arguments);
    };

    // Override the send method
    xhr.send = function (body) {
      requestDetails.requestBody = body;
      xhr.addEventListener("load", function () {
        requestDetails.responseHeaders = xhr.getAllResponseHeaders();
        requestDetails.responseBody = xhr.responseText;

        if (requestDetails.requestHeaders) {
            requestDetails.requestHeaders = JSON.stringify(requestDetails.requestHeaders);
        }
        window._pocket_xhr_.push(requestDetails)
        window.flutter_inappwebview.callHandler('_xhr_record', window._pocket_xhr_);
        // Print request and response details to the console
        console.log(window._pocket_xhr_);
      });

      xhr.__proto__.send.apply(xhr, arguments);
    };

    return xhr;
  };
})();
    """, injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START);
