import 'dart:io';

import 'package:dio/dio.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/logger.dart';

import '../../../../utils/html.dart';

final _dio = Dio()
  ..interceptors.add(LogInterceptor())
  ..options.headers["User-Agent"] =
      "Mozilla/5.0 (iPhone; CPU iPhone OS 13_2_3 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/13.0.3 Mobile/15E148 Safari/604.1";

Future<bool> download(
    Task task, Directory taskFolder, DownProgress progress) async {
  logger.i("start download task: ${task.toJson().toString()}");
  if (task.medias.isEmpty && task.cover.isEmpty) {
    return true;
  }

  var pageUrl = task.redirectUrl.isNotEmpty ? task.redirectUrl : task.url;
  var referer = pageUrl.substring(0, pageUrl.indexOf("/", 8));
  var options = Options(receiveTimeout: 10000, headers: {"referer": referer});

  // cover download
  if (task.cover.isNotEmpty) {
    var name = getFileNameFromUrl(task.cover);
    if (name != null) {
      // if already exist
      var file = "${taskFolder.path}/$name";
      if (!File(file).existsSync()) {
        try {
          await _dio.download(task.cover, file, options: options);
        } catch (e) {
          logger.e("download cover error: $e");
        }
      }
    }
  }

  /*
   multi file use success count as progress
   single file use download progress
   */
  bool singleFile = task.medias.length == 1;
  int successCount = 0;
  progress.call(0, singleFile ? 100 : task.medias.length);
  await Future.forEach<String>(task.medias, (url) async {
    var name = getFileNameFromUrl(url);
    if (name == null) {
      throw Exception("could not get file name from url: $url");
    } else {
      // if already exist
      var file = "${taskFolder.path}/$name";
      if (!File(file).existsSync()) {
        await _dio.download(url, file, options: options,
            onReceiveProgress: (count, total) {
          if (singleFile) {
            progress.call(count, total);
          }
        });
      }
      progress.call(++successCount, task.medias.length);
    }
  });
  return true;
}

typedef DownProgress = void Function(int count, int total);

extension _TaskMediaExtension on Task {
  get medias => _mergeMedia();

  List<String> _mergeMedia() {
    return [...videos, ...images, ...files];
  }
}
