// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';

import 'package:flutter_js/flutter_js.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/data/datasources/local/spider/exceptions.dart';
import 'package:pocket/data/datasources/local/spider/spider_browser.dart';
import 'package:pocket/data/datasources/local/spider/spider_cut_browser.dart';
import 'package:pocket/data/datasources/local/spider/spider_queue.dart';
import 'package:pocket/data/datasources/local/spider/spider_resouce.dart';
import 'package:pocket/domain/models/spider_model.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/logger.dart';
import 'package:tuple/tuple.dart';

import '../../../../utils/html.dart';
import 'spider_js.dart';

typedef ParseResultCall = void Function(Task task);

class SpiderEngine {
  StreamController<String?> spiderParsing = StreamController.broadcast();
  final List<Regex2JS> _regex2JSs = [];
  late final SpiderQueue _queue;
  ParseResultCall? parseResultCall;

  SpiderEngine._internal() {
    _init()
        .then((value) => {logger.d("spider engine initialization complete")});
  }

  Future<void> _init() async {
    SpiderResource().localSpidersStream().stream.listen((scripts) async {
      _regex2JSs.clear();
      await Future.forEach<SpiderScript>(scripts, (node) async {
        var localPath = node.localPath;
        if (localPath != null) {
          _regex2JSs.add(Regex2JS(RegExp(node.triggerRegex), node));
        }
      });
    });

    _regex2JSs.sort((a, b) => b.weight.compareTo(a.weight));
    _queue = SpiderQueue((String url) async {
      spiderParsing.add(url);
      bool processed = false;
      try {
        for (var node in _regex2JSs) {
          if (node.regex.hasMatch(url)) {
            final promiseResolved = await parseData(node.script, url);
            if (promiseResolved.isError) {
              spiderParsing.add(null);
              throw SpiderException(promiseResolved.stringResult);
            }
            var result = jsonDecode(promiseResolved.stringResult);
            if (result is String) {
              result = jsonDecode(result);
            }
            logger.i("code:${result["code"]}");
            logger.i("message:${result["message"]}");
            if (result["code"].toString() != "0") {
              showToast(result["message"]);
              throw SpiderException("${result["code"]}:${result["message"]}");
            }
            var data = result['data'];
            logger.i("redirectUrl:${data["redirectUrl"]}");
            logger.i("title:${data["title"]}");
            logger.i("description:${data["description"]}");
            logger.i("cover:${data["cover"]}");
            logger.i("medias:${data["medias"]}");
            // {"title":"","description":"","richText":true,"cover":{"url":"https://www.xxxxx.com/video/bunney.jpeg","headers":{"user-agent":"Mozilla/5.0...","accept":"*/*","accept-language":"zh-CN,zh..."}},"imgs":[],"videos":[{"url":"https://www.xxxxx.com/video/bunney.mp4","headers":{"user-agent":"Mozilla/5.0...","accept":"*/*","accept-language":"zh-CN,zh..."}}],"files":[]}
            parseResultCall?.call(newTask(
                url,  data["redirectUrl"], data["title"], data["description"],
                richText: data["richText"] ?? false,
                cover: data['cover'] is Map ? Media.fromJson(data['cover']) : null,
                medias: (data['medias'] as List? ?? [])
                    .map((e) => Media.fromJson(e))
                    .toList()));
            processed = true;
            break;
          }
        }
        if (!processed) {
          logger.d("no match for $url");
          var cutBrowser = SpiderCutBrowser(url);
          var cutData = await cutBrowser.getData();
          cutBrowser.destroy();
          var htmlContent = imgSrcFix(cutData.content);
          var images = extractImageUrl(htmlContent);
          var videos = extractVideoUrl(htmlContent);
          logger.d(images);
          for (var element in [...images]) {
            htmlContent = htmlContent.replaceAll(
                element, "./${getFileNameFromUrl(element, type: UrlMediaType.image)}");
            htmlContent = htmlContent.replaceAll(element.replaceAll("&", "&amp;"),
                "./${getFileNameFromUrl(element, type: UrlMediaType.image)}");
          }
          for (var element in [...videos]) {
            htmlContent = htmlContent.replaceAll(
                element, "./${getFileNameFromUrl(element, type: UrlMediaType.video)}");
            htmlContent = htmlContent.replaceAll(element.replaceAll("&", "&amp;"),
                "./${getFileNameFromUrl(element, type: UrlMediaType.video)}");
          }
          parseResultCall?.call(newTask(
              url, cutData.redirectUrl, cutData.title, htmlContent,
              richText: true,
              medias: images
                      .map((e) => Media(e, ContentMainType.image.value))
                      .toList() +
                  videos
                      .map((e) => Media(e, ContentMainType.video.value))
                      .toList()));
          processed = true;
        }
      } catch(e, stack) {
        logger.e(e);
        logger.e(stack);
      } finally {
        spiderParsing.add(null);
      }
      return processed;
    });
  }

  factory SpiderEngine() => _instance;

  static late final SpiderEngine _instance = SpiderEngine._internal();

  void process(String url) {
    _queue.put(url);
  }

  void removeUrl(String url) {
    _queue.remove(url);
  }

  void retryUrl(String url) {
    _queue.retry(url);
  }

  StreamController<Tuple2<List<String>, List<String>>> pendingUrlStream() {
    return _queue.pendingUrlStream();
  }
}

class Regex2JS {
  RegExp regex;
  SpiderScript script;
  int weight;

  Regex2JS(this.regex, this.script, {this.weight = 0});
}
