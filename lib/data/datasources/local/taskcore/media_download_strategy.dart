import 'dart:io';

import 'package:dio/dio.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/constants/strings.dart';
import 'package:pocket/utils/html.dart';
import 'package:pocket/utils/logger.dart';

import 'task_down_progress.dart';

final _dio = Dio()..interceptors.add(LogInterceptor());

_mergeHeader(Media media, String pageUrl) {
  var headers = Map<String, String>.from(media.headers);
  if (!headers.containsKey("User-Agent") &&
      !headers.containsKey("user-agent")) {
    headers["User-Agent"] = globalUserAgent;
  }

  if (!headers.containsKey("Referer") && !headers.containsKey("referer")) {
    headers["Referer"] = pageUrl;
  }
  return headers;
}

Future<bool> _isHls(String url, Map<String, String> headers) async {
  try {
    final response = await _dio.head(url, options: Options(headers: headers));
    if (response.statusCode == 200) {
      final contentType = response.headers['content-type'];
      return true ==
          contentType?.any((element) =>
          element == "application/vnd.apple.mpegurl" ||
              element == "application/x-mpegURL");
    }
  } catch (e) {
    logger.d(e);
  }
  return false;
}

Future<MediaDownloadStrategy> getMediaDownloadStrategy(Media media, String referer) async {
  if (media.type == ContentMainType.video) {
    if (await _isHls(media.url, _mergeHeader(media, referer))) {
      return _M3U8DownloadStrategy();
    }
  }
  return _FileDownloadStrategy();
}

abstract class MediaDownloadStrategy {


  Future<bool> mediaDownload(
      Media media, String folder, String referer, DownProgress progress);

  Future<bool> _fileDownload(String url, String folder,
      Map<String, String> headers, DownProgress progress) async {
    var name = getFileNameFromUrl(url);
    if (name == null) {
      throw Exception("could not get file name from url: $url");
    } else {
      // if already exist
      var file = "$folder/$name";
      if (!File(file).existsSync()) {
        var options = Options(headers: headers);
        await _dio.download(url, file, options: options,
            onReceiveProgress: (count, total) {
          progress.call(count, total);
        });
      }
      return true;
    }
  }
}

class _FileDownloadStrategy extends MediaDownloadStrategy {
  @override
  Future<bool> mediaDownload(
      Media media, String folder, String referer, DownProgress progress) async {
    return _fileDownload(
        media.url, folder, _mergeHeader(media, referer), progress);
  }
}

class _M3U8DownloadStrategy extends MediaDownloadStrategy {
  @override
  Future<bool> mediaDownload(
      Media media, String folder, String referer, DownProgress progress) {
    return _fileDownload(
        media.url, folder, _mergeHeader(media, referer), progress);
  }
}
