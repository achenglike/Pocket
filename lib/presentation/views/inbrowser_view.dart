// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:clipboard/clipboard.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/utils/logger.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/constants/strings.dart';

class InBrowserView extends StatefulWidget {
  const InBrowserView({super.key});

  @override
  _InBrowserViewState createState() => _InBrowserViewState();
}

class _InBrowserViewState extends State<InBrowserView> {
  final GlobalKey webViewKey = GlobalKey();

  InAppWebViewController? webViewController;
  InAppWebViewGroupOptions options = InAppWebViewGroupOptions(
      crossPlatform: InAppWebViewOptions(
          userAgent: globalUserAgent,
          useShouldOverrideUrlLoading: true,
          mediaPlaybackRequiresUserGesture: false),
      android: AndroidInAppWebViewOptions(
        useHybridComposition: true,
      ),
      ios: IOSInAppWebViewOptions(
        allowsInlineMediaPlayback: true,
      ));

  late PullToRefreshController pullToRefreshController;
  List<ConsoleMessage> logs = [];
  String url = "";
  double progress = 0;
  final urlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    pullToRefreshController = PullToRefreshController(
      options: PullToRefreshOptions(
        color: Colors.blue,
      ),
      onRefresh: () async {
        if (Platform.isAndroid) {
          webViewController?.reload();
        } else if (Platform.isIOS) {
          webViewController?.loadUrl(
              urlRequest: URLRequest(url: await webViewController?.getUrl()));
        }
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: urlController,
            decoration: InputDecoration(
              hintText: S.of(context).hintInputUrl,
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  urlController.clear();
                },
              ),
            ),
            keyboardType: TextInputType.url,
            onSubmitted: (value) {
              var url = Uri.parse(value);
              if (url.scheme.isEmpty) {
                url = Uri.parse("https://www.google.com/search?q=" + value);
              }
              webViewController?.loadUrl(urlRequest: URLRequest(url: url));
            },
          ),
          actions: [
            PopupMenuButton(
              itemBuilder: (BuildContext context) {
                return [
                  const PopupMenuItem(child: Text("Show Log"), value: "log"),
                  const PopupMenuItem(
                      child: Text("Show Cookies"), value: "cookies")
                ];
              },
              icon: const Icon(Icons.more_vert_outlined),
              onSelected: (value) async {
                if (value == 'log') {
                  showModalBottomSheet<void>(
                    context: context,
                    builder: (context) {
                      return _LogWidget(logs);
                    },
                  );
                } else if (value == "cookies") {
                  var url = await webViewController?.getUrl();
                  if (url != null) {
                    showModalBottomSheet<void>(
                      context: context,
                      builder: (context) {
                        return _CookiesWidget(url);
                      },
                    );
                  }
                }
              },
            )
          ],
        ),
        body: SafeArea(
            child: Column(children: <Widget>[
          Expanded(
            child: Stack(
              children: [
                InAppWebView(
                  key: webViewKey,
                  // initialUrlRequest:
                  //     URLRequest(url: Uri.parse("https://www.qq.com")),
                  initialOptions: options,
                  pullToRefreshController: pullToRefreshController,
                  onWebViewCreated: (controller) {
                    webViewController = controller;
                  },
                  onLoadStart: (controller, url) {
                    setState(() {
                      this.url = url.toString();
                      urlController.text = this.url;
                    });
                  },
                  androidOnPermissionRequest:
                      (controller, origin, resources) async {
                    return PermissionRequestResponse(
                        resources: resources,
                        action: PermissionRequestResponseAction.GRANT);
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
                      if (await canLaunchUrl(uri)) {
                        // Launch the App
                        // await launchUrl(
                        //   uri,
                        // );
                        // and cancel the request
                        return NavigationActionPolicy.CANCEL;
                      }
                    }
                    return NavigationActionPolicy.ALLOW;
                  },
                  onLoadStop: (controller, url) async {
                    pullToRefreshController.endRefreshing();
                    setState(() {
                      this.url = url.toString();
                      urlController.text = this.url;
                    });
                  },
                  onLoadError: (controller, url, code, message) {
                    pullToRefreshController.endRefreshing();
                    setState(() {
                      logs.add(ConsoleMessage(
                          message:
                              "$url get error code:$code, message:$message",
                          messageLevel: ConsoleMessageLevel.ERROR));
                    });
                  },
                  onProgressChanged: (controller, progress) {
                    if (progress == 100) {
                      pullToRefreshController.endRefreshing();
                    }
                    setState(() {
                      this.progress = progress / 100;
                      urlController.text = this.url;
                    });
                  },
                  onUpdateVisitedHistory: (controller, url, androidIsReload) {
                    setState(() {
                      this.url = url.toString();
                      urlController.text = this.url;
                    });
                  },
                  onConsoleMessage: (controller, consoleMessage) {
                    logger.d(consoleMessage);
                    setState(() {
                      logs.add(consoleMessage);
                    });
                  },
                ),
                progress < 1.0
                    ? LinearProgressIndicator(value: progress)
                    : Container(),
              ],
            ),
          ),
          ButtonBar(
            alignment: MainAxisAlignment.center,
            children: <Widget>[
              ElevatedButton(
                child: const Icon(Icons.arrow_back),
                onPressed: () {
                  webViewController?.goBack();
                },
              ),
              ElevatedButton(
                child: const Icon(Icons.arrow_forward),
                onPressed: () {
                  webViewController?.goForward();
                },
              ),
              ElevatedButton(
                child: const Icon(Icons.refresh),
                onPressed: () {
                  webViewController?.reload();
                },
              ),
            ],
          ),
        ])));
  }
}

class _CookiesWidget extends HookWidget {
  final CookieManager cookieManager = CookieManager.instance();
  final Uri uri;

  _CookiesWidget(this.uri, {Key? key});

  @override
  Widget build(BuildContext context) {
    var loading = useState(true);
    var error = useState<String?>(null);
    var cookies = useState<List<Cookie>>([]);
    useEffect(() {
      cookieManager.getCookies(url: uri).then((value) {
        cookies.value = value;
      }).catchError((err) {
        error.value = err.toString();
      }).whenComplete(() {
        loading.value = false;
      });
      return null;
    }, []);

    return Container(
      padding:
          const EdgeInsets.only(top: 8.0, bottom: 8.0, left: 16.0, right: 16.0),
      width: double.infinity,
      child: Column(
        children: [
          GestureDetector(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${uri.host} Cookies",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.copy_outlined,
                  size: 20,
                ),
              ],
            ),
            onTap: () async {
              var cookies = await cookieManager.getCookies(url: uri);
              if (cookies.isEmpty) {
                showToast(S.of(context).toastNoCookie);
                return;
              }
              var cookiesStr =
                  cookies.map((e) => "${e.name}=${e.value}").toList().join(";");
              await FlutterClipboard.copy(cookiesStr);
              showToast(S.of(context).toastCopyCookie);
            },
          ),
          Expanded(
              child: Stack(
                children: [
                  if (loading.value)
                    const Center(
                      child: CircularProgressIndicator(),
                    ),
                  if (cookies.value.isNotEmpty)
                    ListView.builder(
                        itemCount: cookies.value.length,
                        itemBuilder: (context, index) {
                          return Text(cookies.value[index].toString());
                        }),
                  if (error.value != null) Text('Error: ${error.value}')
                ],
              )
          ),
        ],
      ),
    );
  }
}

class _LogWidget extends HookWidget {
  final List<ConsoleMessage> _log;

  List<ConsoleMessage> get _stringLog {
    return _log.length > 100 ? _log.sublist(_log.length - 100) : _log;
  }

  const _LogWidget(this._log, {Key? key});

  @override
  Widget build(BuildContext context) {
    var showLog = _stringLog;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0, left: 16.0),
          child: Text(
            "Latest 100 log",
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: showLog.length,
            itemBuilder: (context, index) {
              return Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 2, horizontal: 16),
                child: Text(
                  showLog[index].message,
                  style:
                      showLog[index].messageLevel == ConsoleMessageLevel.ERROR
                          ? Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.red)
                          : Theme.of(context).textTheme.bodySmall,
                ),
              );
            },
          ),
        )
      ],
    );
  }
}
