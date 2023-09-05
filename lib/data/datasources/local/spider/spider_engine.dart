import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_js/flutter_js.dart';
import 'package:pocket/data/datasources/local/spider/spider_browser.dart';
import 'package:pocket/data/datasources/local/spider/spider_cut_browser.dart';
import 'package:pocket/data/datasources/local/spider/spider_queue.dart';
import 'package:pocket/data/datasources/local/spider/spider_resouce.dart';
import 'package:pocket/domain/models/spider_model.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/logger.dart';
import 'package:tuple/tuple.dart';

import '../../../../utils/html.dart';

typedef ParseResultCall = void Function(Task task);

class SpiderEngine {
  StreamController<String?> spiderParsing = StreamController();
  late final JavascriptRuntime _jsRuntime = getJavascriptRuntime();
  final List<Regex2JS> _regex2JSs = [];
  late final SpiderQueue _queue;
  ParseResultCall? parseResultCall;

  SpiderEngine._internal() {
    _init()
        .then((value) => {logger.d("spider engine initialization complete")});
  }

  Future<void> _init() async {
    final baseFetch =
        await rootBundle.loadString('packages/flutter_js/assets/js/fetch.js');
    final baseFetchResult = _jsRuntime.evaluate(baseFetch);
    logger.d('Base Fetch JS Result: $baseFetchResult');
    SpiderResource().localSpidersStream().stream.listen((scripts) async {
      _regex2JSs.clear();
      await Future.forEach<SpiderScript>(scripts, (node) async {
        var localPath = node.localPath;
        if (localPath != null) {
          await _loadJS(
              RegExp(node.triggerRegex), node.localPath!, node.entryMethod);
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
            var browser = SpiderBrowser(url);
            var data = await browser.getData();
            browser.destroy();
            var asyncResult = await _jsRuntime.evaluateAsync("""
                ${node.jsEntry}(${data.str()});
              """);
            _jsRuntime.executePendingJob();
            final promiseResolved = await _jsRuntime.handlePromise(asyncResult);
            if (promiseResolved.isError) {
              spiderParsing.add(null);
              throw JSError(promiseResolved.stringResult);
            }
            logger.d(promiseResolved.stringResult);
            var map = jsonDecode(promiseResolved.stringResult);
            logger.d(jsonEncode(map['images']));
            // {"title":"","description":"","richText":true,"cover":{"url":"https://www.xxxxx.com/video/bunney.jpeg","headers":{"user-agent":"Mozilla/5.0...","accept":"*/*","accept-language":"zh-CN,zh..."}},"imgs":[],"videos":[{"url":"https://www.xxxxx.com/video/bunney.mp4","headers":{"user-agent":"Mozilla/5.0...","accept":"*/*","accept-language":"zh-CN,zh..."}}],"files":[]}
            parseResultCall?.call(newTask(
                url, data.redirectUrl, map["title"], map["description"],
                richText: map["richText"] ?? false,
                cover: map['cover'] is Map ? Media.fromJson(map['cover']) : null,
                images: (map['imgs'] as List? ?? [])
                    .map((e) => Media.fromJson(e))
                    .toList(),
                videos: (map['videos'] as List? ?? [])
                    .map((e) => Media.fromJson(e))
                    .toList(),
                files: (map['files'] as List? ?? [])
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
          for (var element in [...images, ...videos]) {
            htmlContent = htmlContent.replaceAll(
                element, "./${getFileNameFromUrl(element)}");
            htmlContent = htmlContent.replaceAll(element.replaceAll("&", "&amp;"),
                "./${getFileNameFromUrl(element)}");
            logger.d(element.replaceAll("&", "&amp;"));
          }
          parseResultCall?.call(newTask(
              url, cutData.redirectUrl, cutData.title, htmlContent,
              richText: true,
              images: images.map((e) => Media(e)).toList(),
              videos: videos.map((e) => Media(e)).toList()));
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

  Future<void> _loadJS(RegExp gexExp, String file, String entryMethod,
      {int weight = 0}) async {
    final jsContent = await File(file).readAsString();
    final revealResult = _jsRuntime.evaluate(jsContent);
    _regex2JSs.add(Regex2JS(gexExp, entryMethod, weight: weight));
  }
}

class Regex2JS {
  RegExp regex;
  String jsEntry;
  int weight;

  Regex2JS(this.regex, this.jsEntry, {this.weight = 0});
}
