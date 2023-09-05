import 'dart:io';

import 'package:dio/dio.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/constants/strings.dart';
import 'package:pocket/utils/logger.dart';

import '../../../../utils/html.dart';

final _dio = Dio()
  ..interceptors.add(LogInterceptor())
  ..options.receiveTimeout = 20000;

_getHeaders(Media media, String pageUrl) {
  var headers = Map<String, String>.from(media.headers);
  if (!headers.containsKey("User-Agent") && !headers.containsKey("user-agent")) {
    headers["User-Agent"] = globalUserAgent;
  }
  if (!headers.containsKey("Referer") && !headers.containsKey("referer")) {
    headers["Referer"] = pageUrl.substring(0, pageUrl.indexOf("/", 8));
  }
  return headers;
}

Future<bool> download(
    Task task, Directory taskFolder, DownProgress progress) async {
  logger.i("start download task: ${task.toJson().toString()}");
  if (task.medias.isEmpty && task.cover == null) {
    return true;
  }

  var pageUrl = task.redirectUrl.isNotEmpty ? task.redirectUrl : task.url;

  // cover download
  if (task.cover != null) {
    var options = Options(headers: _getHeaders(task.cover!, pageUrl));
    var url = task.cover!.url;
    var name = getFileNameFromUrl(url);
    if (name != null) {
      // if already exist
      var file = "${taskFolder.path}/$name";
      if (!File(file).existsSync()) {
        try {
          await _dio.download(url, file, options: options);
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
  await Future.forEach<Media>(task.medias, (media) async {
    var url = media.url;
    var name = getFileNameFromUrl(url);
    if (name == null) {
      throw Exception("could not get file name from url: $url");
    } else {
      // if already exist
      var file = "${taskFolder.path}/$name";
      if (!File(file).existsSync()) {
        var options = Options(headers: _getHeaders(media, pageUrl));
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

  List<Media> _mergeMedia() {
    return [...videos, ...images, ...files];
  }
}
