// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/spider/url_content_cubit.dart';
import 'package:pocket/utils/logger.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

class ManualHtmlContent extends HookWidget {
  const ManualHtmlContent({super.key});

  @override
  Widget build(BuildContext context) {
    final serverCompleter = Completer<HttpServer>();
    final messages = useState<List<String>>(['Server Port is 9100.']);
    final serving = useState<bool>(false);
    useEffect(() {
      Future<Response> _handleRequest(Request request) async {
        switch (request.typeNow()) {
          case _ApiType.ico:
            return _icoRes();
          case _ApiType.indexPage:
            return _indexPage();
          case _ApiType.urlParse:
            return _urlParse(context, request);
          case _ApiType.runJs:
            return _runJs(context, request);
          case _ApiType.unkouwn:
            return Response.notFound('Request for "${request.url}"');
        }
      }

      var handler = const Pipeline()
          .addMiddleware(logRequests(logger: (message, isError) {
        messages.value = [...messages.value, message];
      })).addHandler(_handleRequest);

      Future.value((NetworkInfo()).getWifiIP()).then((ipAddress) {
        return shelf_io.serve(handler, ipAddress!, 9100);
      }).then((server) {
        server.autoCompress = true;
        serverCompleter.complete(server);
        serving.value = true;
        messages.value = [
          ...messages.value,
          'Serving at http://${server.address.host}:${server.port}'
        ];
      }).onError((error, stackTrace) {
        serving.value = false;
        messages.value = [...messages.value, error.toString()];
        logger.e(error);
        logger.e(stackTrace);
      });

      return () {
        serverCompleter.future.then((server) {
          server.close();
          logger.i('Server closed.');
        });
      };
    }, []);

    var colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).titleDevTool),
        actions: [
          Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(
                serving.value
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: serving.value ? colorScheme.primary : colorScheme.error,
              )),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemBuilder: (context, index) => Text(messages.value[index], style: Theme.of(context).textTheme.bodyMedium,),
        itemCount: messages.value.length,
      ),
    );
  }

  Future<Response> _icoRes() async {
    // Load the ICO file from assets
    var iconData = await rootBundle.load('assets/devtool.ico');
    Uint8List iconBytes = iconData.buffer.asUint8List();
    // Return the ICO content as a response
    return Response.ok(iconBytes, headers: {'content-type': 'image/x-icon'});
  }

  Future<Response> _indexPage() async {
    // Load the HTML file from assets
    String htmlContent = await rootBundle.loadString('assets/devtool.html');
    // Return the HTML content as a response
    return Response.ok(htmlContent, headers: {'content-type': 'text/html'});
  }

  Future<Response> _urlParse(BuildContext context, Request request) async {
    Map<String, dynamic> bodyData = await request.postBody();
    var url = bodyData['url'];
    // parse the url
    var htmlData =
        await BlocProvider.of<UrlContentCubit>(context).urlContent(url);
    return _jsonResponse(htmlData.str());
  }

  Future<Response> _runJs(BuildContext context, Request request) async {
    Map<String, dynamic> bodyData = await request.postBody();
    var code = bodyData['code'];
    var entry = bodyData['entry'];
    var data = bodyData['data'];
    // parse the url
    var value = await BlocProvider.of<UrlContentCubit>(context)
        .runJSCode(code, entry, data);
    return _jsonResponse(value);
  }

  Response _jsonResponse(dynamic data,
      {int errorCode = 0, String message = 'success'}) {
    Map<String, dynamic> responseData = {
      'data': data,
      'errorCode': errorCode,
      "message": message,
    };
    return Response.ok(jsonEncode(responseData),
        headers: {'content-type': 'application/json'});
  }
}

extension _ApiTypeParse on Request {
  _ApiType typeNow() {
    if (url.path == '/favicon.ico') {
      return _ApiType.ico;
    } else if (url.path == 'index' || url.path == '') {
      return _ApiType.indexPage;
    } else if (url.path.startsWith("api/parseurl")) {
      return _ApiType.urlParse;
    } else if (url.path.startsWith("api/runjs")) {
      return _ApiType.runJs;
    } else {
      return _ApiType.unkouwn;
    }
  }

  Future<Map<String, dynamic>> postBody() async {
    var requestStr = await readAsString();
    return jsonDecode(requestStr);
  }
}

enum _ApiType { ico, indexPage, urlParse, runJs, unkouwn }
