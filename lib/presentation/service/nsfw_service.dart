// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/nsfw/nsfw_isolate.dart';
import 'package:pocket/utils/nsfw/nsfw_result.dart';

import 'lru_blur_cache.dart';

typedef ModelDownProgress = void Function(int count, int total);

class NsfwService {
  final _dio = Dio();
  final String tfliteFolderName = "tflite_model";
  final String nsfwCache = "nsfw.cache";
  final String nsfwModelName = "nsfw.tflite";
  late Directory tfliteFolder;
  NsfwIsolate? _nsfwIsolate;
  late LruBlurCache _lruBlurCache;

  NsfwService();

  init(String url) async {
    var appDir = await getApplicationSupportDirectory();
    tfliteFolder =
        Directory(appDir.path + Platform.pathSeparator + tfliteFolderName);
    if (!tfliteFolder.existsSync()) {
      tfliteFolder.createSync(recursive: true);
    }
    if (!File(_modelPath).existsSync()) {
      logger.e("nsfw service init: $url");
      downloadModel(url, (count, total) {
        logger.i("${count * 100 / max(total, 1)} / 100 $url");
      });
    }
    _lruBlurCache =
        LruBlurCache(appDir.path + Platform.pathSeparator + nsfwCache);
  }

  Future<void> downloadModel(String url, ModelDownProgress progress) async {
    await _dio.download(url, _modelPath, onReceiveProgress: progress);
  }

  String get _modelPath =>
      tfliteFolder.path + Platform.pathSeparator + nsfwModelName;

  bool get download => File(_modelPath).existsSync();

  Future<bool> sfw(String imagePath) async {
    var cached = _lruBlurCache[imagePath];
    if (cached != null) {
      return cached.isSfw;
    }
    if (download) {
      _nsfwIsolate ??= NsfwIsolate(_modelPath);
      var nsfwResult = await _nsfwIsolate!.sfw(imagePath) ?? NsfwResult(1, 0);
      _lruBlurCache[imagePath] = nsfwResult;
      return nsfwResult.isSfw;
    } else {
      logger.w("nsfw model was not download");
      return true;
    }
  }
}

extension _SfwJudge on NsfwResult {
  bool get isSfw => nsfw < 0.5 && sfw > 0.5;
}
