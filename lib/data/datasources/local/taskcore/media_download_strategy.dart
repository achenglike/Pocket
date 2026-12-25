// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/constants/strings.dart';
import 'package:pocket/utils/extensions/dio_download_extensions.dart';
import 'package:pocket/utils/html.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/math.dart';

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

Future<MediaDownloadStrategy> getMediaDownloadStrategy(
    Media media, String referer) async {
  if (media.type == ContentMainType.video) {
    if (media.checkVideoType == VideoType.hls) {
      return _M3U8DownloadStrategy();
    } else if (media.checkVideoType == VideoType.videoAudio) {
      return _VideoAudioDownloadStrategy();
    }
  }
  return _FileDownloadStrategy();
}

abstract class MediaDownloadStrategy {
  Future<bool> mediaDownload(
      Media media, String folder, String referer, DownProgress progress, CancelToken cancelToken);

  Future<bool> _fileDownload(
      String url,
      String folder,
      String fileName,
      Map<String, String> headers,
      DownProgress progress,
      CancelToken cancelToken) async {
    // if already exist
    var file = "$folder/$fileName";
    if (!File(file).existsSync()) {
      if (!headers.containsKey("Connection") &&
          !headers.containsKey("connection")) {
        headers["Connection"] = "Keep-Alive";
      }
      var options = Options(headers: headers, sendTimeout: const Duration(seconds: 30));

      var maxRetries = 3;
      var retryCount = 0;
      while (retryCount < maxRetries) {
        try {
          logger.i("download: $url");
          await _dio.resumeDownload(url.protocolFix(), file, options: options,
              onReceiveProgress: (count, total) {
            progress.call(count, total);
          }, cancelToken: cancelToken);
          break;
        } catch (e) {
          logger.d(e);
          retryCount++;
          if (e is DioError && e.type == DioErrorType.cancel) {
            rethrow;
          } else if (retryCount < maxRetries) {
            await Future.delayed(const Duration(seconds: 2));
          } else {
            rethrow;
          }
        }
      }
    }
    return true;
  }
}

extension _ProtocolFix on String {
  String protocolFix() {
    return startsWith("//") ? "https:$this" : this;
  }
}

class _FileDownloadStrategy extends MediaDownloadStrategy {
  @override
  Future<bool> mediaDownload(Media media, String folder, String referer,
      DownProgress progress, CancelToken cancelToken) async {
    var name = getFileNameFromUrl(media.url, type: media.type.convertUrlType());
    if (name == null) {
      throw Exception("could not get file name from url: ${media.url}");
    }
    return _fileDownload(media.url, folder, name, _mergeHeader(media, referer),
        progress, cancelToken);
  }
}

class _VideoAudioDownloadStrategy extends MediaDownloadStrategy {
  @override
  Future<bool> mediaDownload(Media media, String folder, String referer,
      DownProgress progress, CancelToken cancelToken) async {
    // download audio
    String audioName = "_audio.audio";
    String? audioUrl = media.audioUrl;
    if (audioUrl == null) {
      throw Exception("${media.url} type VideoAudio did not get audio url");
    }
    // 0-30 for audio download progress, 31-99 for video download progress 100 for ffmpeg process
    progress.call(0, 100);
    bool audioDowned = await _fileDownload(audioUrl, folder, audioName,
        _mergeHeader(media, referer), (now, total) {
          progress.call(mapToRange(now, total, 0, 30), 100);
        }, cancelToken);
    if (!audioDowned) {
      throw Exception("audio url $audioUrl download fail");
    }
    // download video
    String videoName = "_video.video";
    bool videoDowned = await _fileDownload(media.url, folder, videoName,
        _mergeHeader(media, referer), (now, total) {
          progress.call(mapToRange(now, total, 31, 99), 100);
        }, cancelToken);
    if (!videoDowned) {
      throw Exception("video url ${media.url} download fail");
    }
    // merge audio and video
    var outName = getFileNameFromUrl(media.url, type: UrlMediaType.video);
    if (outName == null) {
      throw Exception("could not get file name from url: ${media.url}");
    }
    var inputVideo = "$folder/$videoName";
    var inputAudio = "$folder/$audioName";
    var mp4File = "$folder/$outName";
    // ffmpeg -i _video.video -i _audio.audio -c:v copy -c:a aac output.mp4
    var session = await FFmpegKit.execute(
        "-i $inputVideo -i $inputAudio -c:v copy -c:a aac $mp4File");
    var returnCode = await session.getReturnCode();
    if (ReturnCode.isCancel(returnCode)) {
      throw Exception("${media.url} convert to mp4 cancelled");
    }
    if (!ReturnCode.isSuccess(returnCode)) {
      // Console output generated for this execution
      final output = await session.getOutput();
      logger.e(output);
      throw Exception(
          "${media.url} convert to mp4 fail: ${returnCode.toString()}");
    }
    // delete origin audio video
    await File(inputVideo).delete();
    await File(inputAudio).delete();
    progress.call(100, 100);
    return true;
  }
}

extension _AudioUrlGet on Media {
  String? get audioUrl {
    return ext["audioUrl"];
  }
}

class _M3U8DownloadStrategy extends MediaDownloadStrategy {
  @override
  Future<bool> mediaDownload(Media media, String folder, String referer,
      DownProgress progress, CancelToken cancelToken) async {
    // get url response and take info,
    var responseData =
        await _getRequest(media.url, _mergeHeader(media, referer));
    logger.i("requested url: ${media.url}");
    var m3u8BaseUrl = media.url.substring(0, media.url.lastIndexOf('/') + 1);
    // responseData maybe lines info or ts list
    if (responseData.toString().contains("EXT-X-STREAM-INF")) {
      var maxStream =
          _parseStreamInf(responseData).reduce((currentMax, stream) {
        final currentResolution =
            currentMax.resolution.split('x').map((e) => int.parse(e)).toList();
        final newResolution =
            stream.resolution.split('x').map((e) => int.parse(e)).toList();

        if (newResolution[0] > currentResolution[0] &&
            newResolution[1] > currentResolution[1]) {
          return stream;
        } else {
          return currentMax;
        }
      });
      var tsListUrl = maxStream.url.startsWith("http")
          ? maxStream.url
          : (m3u8BaseUrl + maxStream.url);
      // responseData should be ts list now
      responseData = await _getRequest(tsListUrl, _mergeHeader(media, referer));
      logger.i("requested url: $tsListUrl");
    }
    var tsNames = _parseTS(responseData);
    var tsUrls = tsNames.map(
        (tsUrl) => tsUrl.startsWith("http") ? tsUrl : (m3u8BaseUrl + tsUrl));
    progress.call(0, 100);
    var tsCount = 0;
    Map<int, String> logMap = {};
    await Future.wait(tsUrls.map((tsUrl) async {
      var tsFileName = getFileNameFromUrl(tsUrl);
      if (tsFileName == null) {
        throw Exception("could not get file name from url: $tsUrl");
      }
      await _fileDownload(tsUrl, folder, tsFileName,
          _mergeHeader(media, referer), (count, total) {}, cancelToken);
      progress.call(mapToRange(++tsCount, tsUrls.length, 0, 99), 100);
      logger.i("ts progress:($tsCount/${tsUrl.length})");
      logMap[tsCount] = tsUrl;
    }));
    logger.i("ts all finish");
    logger.i(logMap.entries.map((e) => "${e.key}:${e.value}").join("\n"));
    // save m3u8 info
    var m3n8File = getFileNameFromUrl(media.url);
    if (m3n8File == null) {
      throw Exception("could not get file name from url: ${media.url}");
    } else {
      var fixPathData = responseData.toString();
      for (var tsName in tsNames) {
        fixPathData = fixPathData.replaceFirst(tsName, getFileNameFromUrl(tsName.startsWith("http") ? tsName : (m3u8BaseUrl + tsName))!);
      }
      var m3u8File = "$folder/$m3n8File";
      await File(m3u8File).writeAsString(fixPathData);
      // ffmpeg -i input.m3u8 -c:v copy -c:a aac output.mp4
      var mp4File = "$m3u8File.mp4";
      var session = await FFmpegKit.execute("-i $m3u8File -c:v copy -c:a aac -y $mp4File");
      var returnCode = await session.getReturnCode();
      if (ReturnCode.isCancel(returnCode)) {
        throw Exception("${media.url} convert to mp4 cancelled");
      }
      if (!ReturnCode.isSuccess(returnCode)) {
        // Console output generated for this execution
        final output = await session.getOutput();
        logger.e(output);
        throw Exception("${media.url} convert to mp4 fail: ${returnCode.toString()}");
      }
      // remove hls files
      var tsFiles = Directory(folder).listSync().where((element) => element is File && element.path.endsWith(".ts"));
      await Future.forEach<FileSystemEntity>(tsFiles, (tsFile) async {
        await tsFile.delete();
      });
      await File(mp4File).rename(m3u8File);
      progress.call(100, 100);
    }
    return true;
  }

  _getRequest(String url, Map<String, String> headers) async {
    var response = await _dio.get(url, options: Options(headers: headers));
    return response.data;
  }
}

class _StreamInfo {
  final int programId;
  final int bandwidth;
  final String resolution;
  final double frameRate;
  final String codecs;
  String url;

  _StreamInfo({
    required this.programId,
    required this.bandwidth,
    required this.resolution,
    required this.frameRate,
    required this.codecs,
    required this.url,
  });
}

List<_StreamInfo> _parseStreamInf(String m3u8Content) {
  final lines = m3u8Content.split('\n');
  final streamInfos = <_StreamInfo>[];
  _StreamInfo? currentStream;

  for (final line in lines) {
    if (line.startsWith('#EXT-X-STREAM-INF:')) {
      final attributes = line.substring('#EXT-X-STREAM-INF:'.length).split(',');

      final programId = int.parse(attributes
          .firstWhere((attr) => attr.startsWith('PROGRAM-ID='))
          .split('=')[1]);

      final bandwidth = int.parse(attributes
          .firstWhere((attr) => attr.startsWith('BANDWIDTH='))
          .split('=')[1]);

      final resolution = attributes
          .firstWhere((attr) => attr.startsWith('RESOLUTION='))
          .split('=')[1];

      final frameRate = double.parse(attributes
          .firstWhere((attr) => attr.startsWith('FRAME-RATE='))
          .split('=')[1]);

      final codecs = attributes
          .firstWhere((attr) => attr.startsWith('CODECS='))
          .split('=')[1];

      currentStream = _StreamInfo(
        programId: programId,
        bandwidth: bandwidth,
        resolution: resolution,
        frameRate: frameRate,
        codecs: codecs,
        url: '',
      );
    } else if (currentStream != null) {
      currentStream.url = line.trim();
      streamInfos.add(currentStream);
      currentStream = null;
    }
  }

  return streamInfos;
}

List<String> _parseTS(String m3u8Content) {
  return LineSplitter.split(m3u8Content)
      .where((element) {
        return element.trim().isNotEmpty && !element.startsWith("#");
      })
      .map((e) => e.trim())
      .toList();
}
